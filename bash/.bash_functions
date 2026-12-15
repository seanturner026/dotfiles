gfco() {
  git fetch origin "$1" && git checkout "$1"
}

# wtr — worktree reset: discard all changes and reset to origin/main.
#   usage: wtr
wtr() {
  git rev-parse --is-inside-work-tree >/dev/null 2>&1 || {
    echo "wtr: not inside a git worktree" >&2
    return 1
  }
  git fetch origin || return $?
  git reset --hard origin/main || return $?
  git clean -fd
}

# jira-new — create a Jira ticket: title as arg, clipboard as description,
# assigned to you, then fzf-pick a status to transition to.
#   usage: jira-new "ticket title"
#   env:   JIRA_NEW_PROJECT (default RE), JIRA_NEW_TYPE (default Task)
jira-new() {
  local title="$*"
  if [[ -z "$title" ]]; then
    echo "usage: jira-new <title>  (description is read from clipboard)" >&2
    return 2
  fi

  local project="${JIRA_NEW_PROJECT:-RE}"
  local type="${JIRA_NEW_TYPE:-Task}"
  local me body out key state
  me="$(jira me)" || return $?
  body="$(pbpaste)"

  out="$(jira issue create \
    -p "$project" \
    -t "$type" \
    -s "$title" \
    -a "$me" \
    -b "$body" \
    --no-input 2>&1)"
  local rc=$?
  printf '%s\n' "$out"
  [[ $rc -ne 0 ]] && return $rc

  key="$(printf '%s\n' "$out" | grep -oE "${project}-[0-9]+" | head -n1)"
  if [[ -z "$key" ]]; then
    echo "jira-new: couldn't parse issue key from output" >&2
    return 1
  fi

  state="$(printf 'Backlog\nTo Do\nIn Progress\n(skip)\n' \
    | fzf --prompt="move ${key} to: " --height=8 --layout=reverse --no-info)"
  [[ -z "$state" || "$state" == "(skip)" ]] && return 0

  jira issue move "$key" "$state"
}

# prefect-runs — flow-run pods stuck in ImagePullBackOff/ErrImagePull or older than a day, with Prefect UI links.
#   usage: prefect-runs
prefect-runs() {
  kubectl get pods -n prefect -l prefect.io/flow-run-id -o json \
  | jq -r '
      def age: now - (.metadata.creationTimestamp | fromdateiso8601);
      def fmt: if . >= 86400 then "\(./86400|floor)d" elif . >= 3600 then "\(./3600|floor)h"
                elif . >= 60 then "\(./60|floor)m" else "\(floor)s" end;
      def podenv($n): [.spec.containers[0].env[]? | select(.name == $n) | .value][0];
      def status: (.status.containerStatuses[0].state // {}) as $s
                  | $s.waiting.reason // $s.terminated.reason // .status.phase;
      def ui: (podenv("PREFECT_API_URL") // "")
              | sub("api\\.prefect\\.cloud/api/accounts/"; "app.prefect.cloud/account/")
              | sub("/workspaces/"; "/workspace/");
      ["NAME","AGE","STATUS","FLOW","RUN","URL"],
      (.items | sort_by(.metadata.creationTimestamp) | .[]
        | select((status | IN("ImagePullBackOff", "ErrImagePull")) or age >= 86400)
        | [ .metadata.name, (age|fmt), status,
            .metadata.labels["prefect.io/flow-name"],
            .metadata.labels["prefect.io/flow-run-name"],
            ui + "/runs/flow-run/" + .metadata.labels["prefect.io/flow-run-id"] + "?tab=logs" ])
      | @tsv' \
  | column -t -s $'\t'
}
