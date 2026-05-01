#!/bin/bash
# PreToolUse hook: Reports current Java version on Java-related commands
# If project specifies a required version, warns on mismatch

INPUT=$(cat)
COMMAND=$(echo "$INPUT" | python3 -c "import sys,json; print(json.load(sys.stdin).get('tool_input',{}).get('command',''))" 2>/dev/null)

# Skip if command doesn't look Java-related
if ! echo "$COMMAND" | grep -qiE '(java|javac|mvn|maven|gradle|gradlew|./gradlew|sdk\s+use\s+java)'; then
  exit 0
fi

# --- Current Java version ---
CURRENT_FULL=$(java -version 2>&1 | head -1 | grep -oE '"[^"]+"' | tr -d '"')
CURRENT_MAJOR=$(echo "$CURRENT_FULL" | cut -d'.' -f1)
[ "$CURRENT_MAJOR" = "1" ] && CURRENT_MAJOR=$(echo "$CURRENT_FULL" | cut -d'.' -f2)
CURRENT_DIST=$(basename "$(readlink ~/.sdkman/candidates/java/current 2>/dev/null)" 2>/dev/null)

# --- Detect required Java version from project files ---
find_up() {
  local dir="$PWD"
  while [ "$dir" != "/" ]; do
    [ -f "$dir/$1" ] && echo "$dir/$1" && return 0
    dir=$(dirname "$dir")
  done
  return 1
}

REQUIRED_VERSION=""
SOURCE=""

# 1. .sdkmanrc
SDKMANRC=$(find_up ".sdkmanrc")
if [ -n "$SDKMANRC" ]; then
  REQUIRED_VERSION=$(grep -E '^java=' "$SDKMANRC" | head -1 | cut -d'=' -f2 | tr -d '[:space:]')
  SOURCE=".sdkmanrc"
fi

# 2. .java-version
if [ -z "$REQUIRED_VERSION" ]; then
  F=$(find_up ".java-version")
  if [ -n "$F" ]; then
    REQUIRED_VERSION=$(head -1 "$F" | tr -d '[:space:]')
    SOURCE=".java-version"
  fi
fi

# 3. pom.xml
if [ -z "$REQUIRED_VERSION" ]; then
  POM=$(find_up "pom.xml")
  if [ -n "$POM" ]; then
    REQUIRED_VERSION=$(python3 -c "
import xml.etree.ElementTree as ET, sys
ns = {'m': 'http://maven.apache.org/POM/4.0.0'}
tree = ET.parse('$POM')
root = tree.getroot()
for tag in ['java.version', 'maven.compiler.source', 'maven.compiler.release']:
    el = root.find(f'.//m:properties/m:{tag}', ns) if root.tag.startswith('{') else root.find(f'.//properties/{tag}')
    if el is not None and el.text:
        print(el.text.strip())
        sys.exit(0)
" 2>/dev/null)
    [ -n "$REQUIRED_VERSION" ] && SOURCE="pom.xml"
  fi
fi

# 4. build.gradle / build.gradle.kts
if [ -z "$REQUIRED_VERSION" ]; then
  GRADLE=$(find_up "build.gradle.kts")
  [ -z "$GRADLE" ] && GRADLE=$(find_up "build.gradle")
  if [ -n "$GRADLE" ]; then
    REQUIRED_VERSION=$(grep -oE '(sourceCompatibility|JavaVersion\.VERSION_|languageVersion\.set\(JavaLanguageVersion\.of\()\s*[=(]?\s*["]?([0-9]+)["]?' "$GRADLE" | grep -oE '[0-9]+' | head -1)
    [ -n "$REQUIRED_VERSION" ] && SOURCE="$(basename "$GRADLE")"
  fi
fi

REQUIRED_MAJOR=$(echo "$REQUIRED_VERSION" | grep -oE '^[0-9]+')

# --- Output ---
echo "[Java Hook] Current: Java ${CURRENT_MAJOR} (${CURRENT_DIST:-unknown})"

if [ -n "$REQUIRED_MAJOR" ] && [ "$CURRENT_MAJOR" != "$REQUIRED_MAJOR" ]; then
  SDKMAN_MATCH=$(ls ~/.sdkman/candidates/java/ 2>/dev/null | grep -v current | grep "^${REQUIRED_MAJOR}\." | head -1)
  echo "[Java Hook] MISMATCH! Project requires Java ${REQUIRED_MAJOR} (from ${SOURCE})"
  if [ -z "$SDKMAN_MATCH" ]; then
    echo "[Java Hook] Java ${REQUIRED_MAJOR} is not installed. Installing via SDKMAN..."
    source "$HOME/.sdkman/bin/sdkman-init.sh" 2>/dev/null
    INSTALL_VERSION=$(sdk list java 2>/dev/null | grep -oE "${REQUIRED_MAJOR}\.[0-9.]*-amzn" | head -1)
    [ -z "$INSTALL_VERSION" ] && INSTALL_VERSION=$(sdk list java 2>/dev/null | grep -oE "${REQUIRED_MAJOR}\.[0-9.]+-[a-z]+" | head -1)
    if [ -n "$INSTALL_VERSION" ]; then
      echo "[Java Hook] Installing Java ${INSTALL_VERSION}..."
      sdk install java "$INSTALL_VERSION" <<< "n" 2>&1 | tail -1
      SDKMAN_MATCH="$INSTALL_VERSION"
    else
      echo "[Java Hook] ERROR: Could not find Java ${REQUIRED_MAJOR} candidate in SDKMAN."
      echo "[Java Hook] Install manually: sdk install java <version>"
    fi
  fi
  if [ -n "$SDKMAN_MATCH" ]; then
    echo "[Java Hook] Fix: prepend to command:"
    echo "  export JAVA_HOME=\$HOME/.sdkman/candidates/java/${SDKMAN_MATCH} && export PATH=\$JAVA_HOME/bin:\$PATH"
  fi
elif [ -n "$REQUIRED_MAJOR" ]; then
  echo "[Java Hook] OK - matches project requirement (Java ${REQUIRED_MAJOR}, from ${SOURCE})"
fi

exit 0
