-- Client bridge. Open on purpose. The script needs no framework; this is the place to connect it to yours.
Bridge = {}

-- Return false and the character does not react (cuffed, in a minigame, on a stretcher...). Clothes get wet all the same.
function Bridge.canReact()
    local state = LocalPlayer.state
    return not (state.isCuffed or state.isDead or state.dead or state.isLaststand or state.invBusy)
end

-- Messages. The default is the script's own small line; return true here if you show it yourself.
function Bridge.notify(message, kind)
    return false
end
