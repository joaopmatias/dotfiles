#!/usr/bin/env bash

# <xbar.title>my_menubar</xbar.title>
# <xbar.version>v2.1.0</xbar.version>
# <xbar.author>Joao</xbar.author>
# <xbar.author.github>joaopmatias</xbar.author.github>
# <xbar.desc>org-pomodoro timer, plus email and a meeting-notes prompt to the clipboard</xbar.desc>
# <xbar.dependencies>emacs</xbar.dependencies>
# <xbar.var>string(VAR_USER_EMAIL="joaopmatias"): Email to copy.</xbar.var>

# xbar runs plugins with a minimal PATH
export PATH="/opt/homebrew/bin:$PATH"

MEETING_PROMPT="list comprehensive points, questions or concerns mentioned throughout the meeting and what is their status. be thorough"

copy() { printf '%s' "$1" | pbcopy; }

# Okta via pass + oathtool (disabled; needs `pass init` and `brew install oath-toolkit`)
# PASS_PREFIX="work/okta"             # pass entries: $PASS_PREFIX/password and $PASS_PREFIX/2fa
# okta_pw()  { pass "$PASS_PREFIX/password" | head -n1; }
# okta_2fa() { oathtool -b --totp "$(pass "$PASS_PREFIX/2fa" | head -n1)"; }

case "${1:-}" in
  next)           emacsclient -e "(org-pomodoro '(16))" >/dev/null; exit ;;
  user_email)     copy "$2"; exit ;;
  meeting_prompt) copy "$MEETING_PROMPT"; exit ;;
  # okta_pw)      copy "$(okta_pw)"; exit ;;
  # okta_2fa)     copy "$(okta_2fa)"; exit ;;
  # okta_pw+2fa)  copy "$(okta_pw),$(okta_2fa)"; exit ;;
esac

# Menu bar title: pomodoro count and time left (falls back when Emacs isn't running)
if title="$(emacsclient -e '(format "%d 🍅 %s"
  org-pomodoro-count
  (if (eq org-pomodoro-state :overtime)
      (format "+%s" (format-seconds org-pomodoro-time-format (- (org-pomodoro-remaining-seconds))))
    (format-seconds org-pomodoro-time-format (org-pomodoro-remaining-seconds))))' 2>/dev/null)"; then
  echo "${title//\"/}"
else
  echo "-🍅 --:--"
fi

echo "---"
echo "⏱️ next pomodoro cycle | shell=\"$0\" param1=next terminal=false"
echo "---"
echo "🙂 $VAR_USER_EMAIL | shell=\"$0\" param1=user_email param2=\"$VAR_USER_EMAIL\" terminal=false"
echo "📝 meeting notes prompt | shell=\"$0\" param1=meeting_prompt terminal=false"
# echo "---"
# echo "🔑 okta password | shell=\"$0\" param1=okta_pw terminal=false"
# echo "🔑 okta 2fa code | shell=\"$0\" param1=okta_2fa terminal=false"
# echo "🔑 okta password,2fa | shell=\"$0\" param1=okta_pw+2fa terminal=false"
echo "---"
echo "🔄 refresh | refresh=true"
