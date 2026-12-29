function main() as string
    m.top = { visible: true }
    m.phase = "awaiting"
    m.statusFrame = { width: 600 }
    m.statusLabel = { boundingRect: labelBounds }
    m.statusSpinner = { visible: true, width: 30, height: 30 }
    m.pollTimer = {}
    results = {}
    cases = driverCases()
    for each name in ["empty", "offline", "pending", "success"]
        m.checkCodeTask = { unobserveField: ignoreField }
        m.pollTimer.control = "stop"
        onCheckCodeMatchResponse({ getData: readBody, body: cases[name] })
        results[name] = { text: m.statusLabel.text, timer: m.pollTimer.control, delay: m.pollTimer.duration }
    end for
    return formatJson(results)
end function

function readBody()
    return m.body
end function

sub ignoreField(field)
end sub

function labelBounds()
    return { width: 300 }
end function

sub setDialogNodeColor(node, colorName)
end sub
