[[ -n ${functions[_direnv_hook]} ]] && _direnv_hook

if [[ -v HOMEBREW_PREFIX ]] && [[ -d $HOMEBREW_PREFIX/lib/node_modules/update-nodejs-notifier ]]; then
  node -e "require('$HOMEBREW_PREFIX/lib/node_modules/update-nodejs-notifier').updateNodejsNotifier({
    notSupported: true,
    stableMajor: false,
    stableMinor: false,
    stablePatch: false,
    notify: ({message}) => console.log(message)
  })"
fi
