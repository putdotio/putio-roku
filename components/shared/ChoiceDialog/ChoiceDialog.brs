sub init()
    m.top.focusable = true
    m.scrim = m.top.findNode("scrim")
    m.panelGroup = m.top.findNode("panelGroup")
    m.panelShadow = m.top.findNode("panelShadow")
    m.panel = m.top.findNode("panel")
    m.panelBorderTop = m.top.findNode("panelBorderTop")
    m.panelBorderRight = m.top.findNode("panelBorderRight")
    m.panelBorderBottom = m.top.findNode("panelBorderBottom")
    m.panelBorderLeft = m.top.findNode("panelBorderLeft")
    m.titleLabel = m.top.findNode("titleLabel")
    m.divider = m.top.findNode("divider")
    m.messageLabel = m.top.findNode("messageLabel")
    m.rows = m.top.findNode("rows")
    m.rowNodes = []
    m.closeOnKeyRelease = false
    m.pendingItemSelected = invalid

    applyDialogScrim(m.scrim)
    applyDialogPanelColors(m.panel, m.panelShadow, m.panelBorderTop, m.panelBorderRight, m.panelBorderBottom, m.panelBorderLeft)
    applyDialogTextColors(m.titleLabel, invalid)
    applyTypography(m.titleLabel, "h1")
    setDialogNodeColor(m.divider, "border")
    setDialogNodeColor(m.messageLabel, "textMuted")
    applyTypography(m.messageLabel, "small")
    renderChoiceDialog()
end sub

function choiceDialogMetrics() as object
    panelWidth = 756
    border = uiBorderWidth()
    padding = 42
    titleTop = 36
    titleHeight = 54
    dividerY = titleTop + titleHeight + 27
    messageY = dividerY + border + 30
    messageHeight = 90
    rowHeight = 93

    return {
        panelWidth: panelWidth,
        border: border,
        padding: padding,
        titleTop: titleTop,
        titleHeight: titleHeight,
        dividerY: dividerY,
        messageY: messageY,
        messageHeight: messageHeight,
        rowsY: messageY + messageHeight + 12,
        rowsYWithoutMessage: dividerY + border + 12,
        rowWidth: panelWidth - (border * 2),
        rowHeight: rowHeight,
        checkSize: 42,
        checkGap: 24,
        bottomPadding: 21,
    }
end function

sub onSelectedIndexChange()
    m.top.focusedIndex = m.top.selectedIndex
    renderChoiceDialog()
end sub

sub ensureChoiceRows(count as integer)
    while m.rowNodes.count() < count
        row = m.rows.createChild("Group")
        background = row.createChild("Rectangle")
        check = row.createChild("Poster")
        label = row.createChild("Label")
        check.uri = "pkg:/images/icons/check.png"
        check.loadDisplayMode = "scaleToFit"
        label.vertAlign = "center"
        setDialogNodeColor(background, "focus")
        setDialogNodeColor(check, "primary")
        setDialogNodeColor(label, "text")
        applyTypography(label, "body")
        m.rowNodes.push({ node: row, background: background, check: check, label: label })
    end while
end sub

sub renderChoiceDialog()
    if m.rows = invalid
        return
    end if

    items = m.top.items
    if items = invalid
        items = []
    end if

    ensureChoiceRows(items.count())
    metrics = choiceDialogMetrics()
    hasMessage = m.top.message <> ""
    rowsY = metrics.rowsYWithoutMessage
    if hasMessage
        rowsY = metrics.rowsY
    end if

    panelHeight = rowsY + (items.count() * metrics.rowHeight) + metrics.bottomPadding + metrics.border
    layoutChoiceDialogPanel(metrics, panelHeight)

    contentWidth = metrics.panelWidth - (metrics.padding * 2)
    m.titleLabel.text = m.top.title
    m.titleLabel.translation = [metrics.padding, metrics.titleTop]
    m.titleLabel.width = contentWidth
    m.titleLabel.height = metrics.titleHeight
    m.divider.translation = [metrics.border, metrics.dividerY]
    m.divider.width = metrics.rowWidth
    m.divider.height = metrics.border
    m.messageLabel.visible = hasMessage
    m.messageLabel.text = m.top.message
    m.messageLabel.translation = [metrics.padding, metrics.messageY]
    m.messageLabel.width = contentWidth
    m.messageLabel.height = metrics.messageHeight
    m.rows.translation = [metrics.border, rowsY]

    labelX = metrics.padding - metrics.border + metrics.checkSize + metrics.checkGap
    for i = 0 to m.rowNodes.count() - 1
        row = m.rowNodes[i]
        row.node.visible = i < items.count()
        if row.node.visible
            row.node.translation = [0, i * metrics.rowHeight]
            row.background.width = metrics.rowWidth
            row.background.height = metrics.rowHeight
            row.background.visible = i = m.top.focusedIndex
            row.check.translation = [metrics.padding - metrics.border, uiSnap(Int((metrics.rowHeight - metrics.checkSize) / 2))]
            row.check.width = metrics.checkSize
            row.check.height = metrics.checkSize
            row.check.visible = i = m.top.selectedIndex
            row.label.translation = [labelX, 0]
            row.label.width = metrics.rowWidth - labelX - metrics.padding
            row.label.height = metrics.rowHeight
            row.label.text = items[i]
        end if
    end for
end sub

sub layoutChoiceDialogPanel(metrics as object, panelHeight as integer)
    panelWidth = metrics.panelWidth
    border = metrics.border
    m.panel.width = panelWidth
    m.panel.height = panelHeight
    m.panelShadow.width = panelWidth
    m.panelShadow.height = panelHeight
    m.panelShadow.translation = [uiShadowOffset(), uiShadowOffset()]
    m.panelBorderTop.width = panelWidth
    m.panelBorderTop.height = border
    m.panelBorderRight.translation = [panelWidth - border, 0]
    m.panelBorderRight.width = border
    m.panelBorderRight.height = panelHeight
    m.panelBorderBottom.translation = [0, panelHeight - border]
    m.panelBorderBottom.width = panelWidth
    m.panelBorderBottom.height = border
    m.panelBorderLeft.width = border
    m.panelBorderLeft.height = panelHeight
    m.panelGroup.translation = [uiCenterX(panelWidth), uiCenterY(panelHeight)]
end sub

sub closeChoiceDialog()
    m.top.visible = false
    m.top.wasClosed = true
end sub

function onKeyEvent(key as string, press as boolean) as boolean
    if m.top.visible = false
        return false
    end if

    if press = false
        if m.closeOnKeyRelease
            m.closeOnKeyRelease = false
            pendingItemSelected = m.pendingItemSelected
            m.pendingItemSelected = invalid
            if pendingItemSelected <> invalid
                m.top.itemSelected = pendingItemSelected
            end if
            closeChoiceDialog()
        end if
        return true
    end if

    items = m.top.items
    itemCount = 0
    if items <> invalid
        itemCount = items.count()
    end if

    if isBackKey(key)
        m.pendingItemSelected = invalid
        m.closeOnKeyRelease = true
    else if normalizeKey(key) = "up" and m.top.focusedIndex > 0
        m.top.focusedIndex = m.top.focusedIndex - 1
    else if normalizeKey(key) = "down" and m.top.focusedIndex < itemCount - 1
        m.top.focusedIndex = m.top.focusedIndex + 1
    else if isSelectKey(key) and itemCount > 0
        m.pendingItemSelected = m.top.focusedIndex
        m.closeOnKeyRelease = true
    end if

    return true
end function
