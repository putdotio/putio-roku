function init()
    ensureFileListItemNodes()
end function

sub ensureFileListItemNodes()
    if m.focusBackground = invalid
        m.focusBackground = m.top.findNode("focusBackground")
        m.icon = m.top.findNode("icon")
        m.title = m.top.findNode("title")
        m.description = m.top.findNode("description")
        m.playbackMark = m.top.findNode("playbackMark")
        m.spinner = m.top.findNode("spinner")
        m.spinnerAnimation = m.top.FindNode("spinnerAnimation")
        setDialogNodeColor(m.title, "text")
        setDialogNodeColor(m.description, "textMuted")
        setDialogNodeColor(m.playbackMark, "textMuted")
        applyTypography(m.title, "h2")
        applyTypography(m.description, "caption")
    end if

    applyListItemFocusBackground(m.focusBackground)
end sub

sub itemContentChanged()
    ensureFileListItemNodes()
    if m.top.itemContent = invalid
        return
    end if

    file = m.top.itemContent.file
    isLoading = m.top.itemContent.isLoading
    configureLayout()
    setIcon(file)
    setTitle(file)
    setDescription(file)
    applyListItemLoading(m.spinner, m.spinnerAnimation, isLoading)
    setPlaybackMark(file)
end sub

sub updateFocus()
    ensureFileListItemNodes()
    if m.focusBackground <> invalid
        m.focusBackground.visible = false
    end if
end sub

sub configureLayout()
    ensureFileListItemNodes()

    rowWidth = normalizeListItemRowWidth(m.top.itemContent.rowWidth)
    applyListItemFocusBackground(m.focusBackground, rowWidth)

    m.title.width = listItemMainTextWidth(rowWidth)
end sub

sub setTitle(file)
    m.title.text = file.name
end sub

sub setDescription(file)
    size = convertSize(file.size)
    date = convertDate(file.created_at)
    m.description.text = size + " - " + date
end sub

sub setIcon(file)
    fileType = file.file_type
    iconName = "file-other"
    iconMap = {
        FOLDER: "file-folder"
        VIDEO: "file-video"
        AUDIO: "file-audio"
        IMAGE: "file-image"
        TEXT: "file-text"
    }

    if iconMap[fileType] <> invalid
        iconName = iconMap[fileType]
    end if

    m.icon.uri = "pkg:/images/icons/" + iconName + ".png"

    ' put.io TV identity tints every file-type glyph brand-yellow.
    setDialogNodeColor(m.icon, "primary")
end sub

sub setPlaybackMark(file)
    mark = getFileRowPlaybackMark(file.file_type, file.start_from, getAccountRowPlayedThresholdPercent())
    if mark = invalid
        m.playbackMark.visible = false
        m.playbackMark.audioGuideText = ""
        return
    end if

    m.playbackMark.uri = mark.uri
    m.playbackMark.opacity = mark.opacity
    m.playbackMark.audioGuideText = mark.label
    m.playbackMark.visible = true
end sub
