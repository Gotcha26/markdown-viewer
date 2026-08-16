
md.icon = ({storage: {state, defaults}}) => () => {

  setTimeout(() => {
    // icon() is called once at startup, before the async storage read has
    // necessarily resolved; fall back to the defaults rather than throwing
    var settings = state.settings || defaults.settings

    chrome.action.setIcon({
      path: [16, 19, 38, 48, 128].reduce((all, size) => (
        all[size] = `/icons/${settings.icon}/${size}x${size}.png`,
        all
      ), {})
    })
  }, 100)
}
