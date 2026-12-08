#!/usr/bin/env bash
set -euo pipefail

cd "${GITHUB_WORKSPACE:?GITHUB_WORKSPACE is not set}"

fail() {
  echo "::error::$1" >&2
  exit 1
}

validate_relative_path() {
  case "$1" in
    ""|/*|../*|*/../*|*/..)
      fail "Expected a repository-relative file path, got '$1'."
      ;;
  esac
}

cd "${GITHUB_WORKSPACE:?GITHUB_WORKSPACE is not set}"

validate_relative_path "$SYSTEM_PROMPT_FILE"
validate_relative_path "$USER_INPUT_FILE"
validate_relative_path "$OUTPUT_FILE"

[[ -r "$SYSTEM_PROMPT_FILE" ]] || fail "System prompt file not found or unreadable: $SYSTEM_PROMPT_FILE"
[[ -r "$USER_INPUT_FILE" ]] || fail "User input file not found or unreadable: $USER_INPUT_FILE"
[[ -n "$AZURE_OPENAI_API_KEY" ]] || fail "Azure OpenAI API key is empty."

MAX_INPUT_BYTES=25000
prompt_size_bytes="$(wc -c < "$SYSTEM_PROMPT_FILE" | tr -d '[:space:]')"
input_size_bytes="$(wc -c < "$USER_INPUT_FILE" | tr -d '[:space:]')"
echo "System prompt size: ${prompt_size_bytes} bytes"
echo "User input size: ${input_size_bytes} bytes"

if (( input_size_bytes > MAX_INPUT_BYTES )); then
  fail "User input exceeds ${MAX_INPUT_BYTES} bytes (${input_size_bytes} bytes); refusing to call the model."
fi

endpoint="${AZURE_OPENAI_ENDPOINT%/}"
[[ "$endpoint" == https://* ]] || fail "Azure OpenAI endpoint must use HTTPS."

jq -en --arg value "$TEMPERATURE" '$value | tonumber' >/dev/null ||
  fail "Temperature must be a valid number."

deployment_path="$(jq -rn --arg value "$AZURE_OPENAI_DEPLOYMENT" '$value | @uri')"
api_version_query="$(jq -rn --arg value "$AZURE_OPENAI_API_VERSION" '$value | @uri')"
request_file="$(mktemp)"
response_file="$GITHUB_WORKSPACE/.aoai.response.json"
telemetry_file="$GITHUB_WORKSPACE/ai-telemetry.json"
output_path="$GITHUB_WORKSPACE/$OUTPUT_FILE"
mkdir -p "$(dirname "$output_path")"
trap 'rm -f "$request_file"' EXIT

jq -n \
  --rawfile system "$SYSTEM_PROMPT_FILE" \
  --rawfile user "$USER_INPUT_FILE" \
  --argjson temperature "$TEMPERATURE" \
  '{messages: [{role: "system", content: $system}, {role: "user", content: $user}], temperature: $temperature}' \
  > "$request_file"

: > "$response_file"
start_time="$(date +%s)"
set +e
curl_result="$(
  curl --silent --show-error \
    --connect-timeout 20 \
    --max-time 120 \
    --output "$response_file" \
    --write-out '%{http_code}' \
    --request POST \
    --header "Content-Type: application/json" \
    --header "api-key: $AZURE_OPENAI_API_KEY" \
    --data-binary "@$request_file" \
    "$endpoint/openai/deployments/$deployment_path/chat/completions?api-version=$api_version_query"
)"
curl_exit=$?
set -e
duration_seconds="$(( $(date +%s) - start_time ))"
http_status="${curl_result:-000}"

total_tokens=""
prompt_tokens=""
completion_tokens=""
response_valid=false

if [[ "$curl_exit" -eq 0 && "$http_status" =~ ^2[0-9][0-9]$ ]] &&
  jq -e '
    (.choices[0].message.content | type == "string" and length > 0)
    and (.usage.total_tokens | type == "number")
    and (.usage.prompt_tokens | type == "number")
    and (.usage.completion_tokens | type == "number")
  ' "$response_file" >/dev/null; then
  total_tokens="$(jq -r '.usage.total_tokens' "$response_file")"
  prompt_tokens="$(jq -r '.usage.prompt_tokens' "$response_file")"
  completion_tokens="$(jq -r '.usage.completion_tokens' "$response_file")"
  jq -er '.choices[0].message.content | select(type == "string" and length > 0)' \
    "$response_file" > "$output_path"
  response_valid=true
fi

jq -n \
  --arg generated_at "$(date -u +%Y-%m-%dT%H:%M:%SZ)" \
  --arg http_status "$http_status" \
  --argjson duration_seconds "$duration_seconds" \
  --argjson prompt_size_bytes "$prompt_size_bytes" \
  --argjson input_size_bytes "$input_size_bytes" \
  --arg total_tokens "$total_tokens" \
  --arg prompt_tokens "$prompt_tokens" \
  --arg completion_tokens "$completion_tokens" \
  'def number_or_null: if . == "" then null else tonumber end;
   {
     generated_at: $generated_at,
     http_status: $http_status,
     duration_seconds: $duration_seconds,
     prompt_size_bytes: $prompt_size_bytes,
     input_size_bytes: $input_size_bytes,
     total_tokens: ($total_tokens | number_or_null),
     prompt_tokens: ($prompt_tokens | number_or_null),
     completion_tokens: ($completion_tokens | number_or_null)
   }' > "$telemetry_file"

{
  printf 'http_status=%s\n' "$http_status"
  printf 'duration_seconds=%s\n' "$duration_seconds"
  printf 'total_tokens=%s\n' "$total_tokens"
  printf 'prompt_tokens=%s\n' "$prompt_tokens"
  printf 'completion_tokens=%s\n' "$completion_tokens"
  printf 'prompt_size_bytes=%s\n' "$prompt_size_bytes"
  printf 'input_size_bytes=%s\n' "$input_size_bytes"
} >> "${GITHUB_OUTPUT:?GITHUB_OUTPUT is not set}"

if [[ "$curl_exit" -ne 0 ]]; then
  fail "Azure OpenAI request failed (curl exit code $curl_exit, HTTP status $http_status)."
fi

if [[ ! "$http_status" =~ ^2[0-9][0-9]$ ]]; then
  fail "Azure OpenAI returned HTTP status $http_status."
fi

if [[ "$response_valid" != true ]]; then
  fail "Azure OpenAI response did not contain generated text and token usage."
fi
