sub init()
    m.storyList = m.top.findNode("storyList")
    m.background = m.top.findNode("background")
    m.listView = m.top.findNode("listView")
    m.detailView = m.top.findNode("detailView")
    m.title = m.top.findNode("title")
    m.subtitle = m.top.findNode("subtitle")
    m.listDivider = m.top.findNode("listDivider")
    m.listStorySection = m.top.findNode("listStorySection")
    m.listStoryTitle = m.top.findNode("listStoryTitle")
    m.listStoryDescription = m.top.findNode("listStoryDescription")
    m.storySection = m.top.findNode("storySection")
    m.storyTitle = m.top.findNode("storyTitle")
    m.storyDescription = m.top.findNode("storyDescription")
    m.previewHost = m.top.findNode("previewHost")
    m.pendingStoryId = ""
    m.focusedStoryRowIndex = -1
    m.currentStoryIndex = 0
    m.currentPreview = invalid
    m.viewMode = "list"
    m.dialogPreviewTranslation = [0, 0]
    m.rowPreviewTranslation = [340, 240]
    applyLabStyle()

    m.stories = [
        {
            id: "typography-gt-america",
            title: "Typography / GT America",
            listTitle: "Type / GT America",
            section: "Foundations",
            description: "Brand-font probe. Renders sample strings in the Roku system font (today) next to GT America (regular/medium/bold) at the sizes the app uses, to judge on-device legibility.",
            component: "typography",
        },
        {
            id: "screen-header",
            title: "ScreenHeader / branded title",
            listTitle: "Type / header",
            section: "Foundations",
            description: "Overhang keeps the logo, options affordance and background; the title is a GT America Label of our own. Checks the brand title lands where the built-in one did and that the logo divider still draws with an empty Overhang title.",
            component: "screenHeader",
        },
        {
            id: "app-dialog-empty",
            title: "AppDialog / no message",
            listTitle: "App / empty",
            section: "Dialogs",
            description: "Exit-style dialog. Two buttons, no body text, compact vertical rhythm.",
            component: "appDialog",
        },
        {
            id: "app-dialog-message",
            title: "AppDialog / message",
            listTitle: "App / message",
            section: "Dialogs",
            description: "Generic settings or playback error dialog with a body message and one action.",
            component: "appDialog",
        },
        {
            id: "app-dialog-playback-error",
            title: "AppDialog / playback error",
            listTitle: "App / playback error",
            section: "Dialogs",
            description: "Playback that stopped after the first frame: Retry resumes at the same position.",
            component: "appDialog",
        },
        {
            id: "app-dialog-cant-play-not-ready",
            title: "AppDialog / can't play not ready",
            listTitle: "Can't play / not ready",
            section: "Dialogs",
            description: "This video has no media info yet. Offers Play with Standard.",
            component: "appDialog",
        },
        {
            id: "app-dialog-cant-play-playback-issue",
            title: "AppDialog / can't play playback issue",
            listTitle: "Can't play / playback issue",
            section: "Dialogs",
            description: "The original file carries a put.io playback issue. Offers Play with Standard.",
            component: "appDialog",
        },
        {
            id: "app-dialog-cant-play-container",
            title: "AppDialog / can't play container",
            listTitle: "Can't play / container",
            section: "Dialogs",
            description: "Direct play of a container this Roku can't open. Offers Play with Standard.",
            component: "appDialog",
        },
        {
            id: "app-dialog-cant-play-video",
            title: "AppDialog / can't play video",
            listTitle: "Can't play / video",
            section: "Dialogs",
            description: "Direct play of a video codec, profile or level this Roku can't decode. Offers Play with Standard.",
            component: "appDialog",
        },
        {
            id: "app-dialog-cant-play-audio",
            title: "AppDialog / can't play audio",
            listTitle: "Can't play / audio",
            section: "Dialogs",
            description: "Direct play of an audio codec this Roku can't decode. Offers Play with Standard.",
            component: "appDialog",
        },
        {
            id: "app-dialog-cant-play-decoder-error",
            title: "AppDialog / can't play decoder error",
            listTitle: "Can't play / decoder error",
            section: "Dialogs",
            description: "The original failed before its first frame and has no converted copy. Offers Play with Standard.",
            component: "appDialog",
        },
        {
            id: "app-dialog-cant-play-standard",
            title: "AppDialog / can't play on Standard",
            listTitle: "Can't play / Standard",
            section: "Dialogs",
            description: "Standard can't stream this original's format: Back is the only action.",
            component: "appDialog",
        },
        {
            id: "app-dialog-cant-play-standard-decoder",
            title: "AppDialog / can't play Standard decoder error",
            listTitle: "Can't play / Standard decoder error",
            section: "Dialogs",
            description: "The HLS stream failed before its first frame: Back is the only action.",
            component: "appDialog",
        },
        {
            id: "app-dialog-connection-lost",
            title: "AppDialog / connection lost",
            listTitle: "Connection lost",
            section: "Dialogs",
            description: "A network error after the first frame: Retry plays from the same position.",
            component: "appDialog",
        },
        {
            id: "app-dialog-conversion-failed",
            title: "AppDialog / conversion failed",
            listTitle: "Conversion failed",
            section: "Dialogs",
            description: "The server conversion ended in ERROR or NOT_AVAILABLE: Retry starts it again.",
            component: "appDialog",
        },
        {
            id: "app-dialog-link-expired",
            title: "AppDialog / link expired",
            listTitle: "Link expired",
            section: "Dialogs",
            description: "The stream link failed again after one refetch: Retry gets a fresh link.",
            component: "appDialog",
        },
        {
            id: "app-dialog-update",
            title: "AppDialog / update available",
            listTitle: "App / update",
            section: "Dialogs",
            description: "Launch notice when roku.put.io has a newer sideload build than the installed one.",
            component: "appDialog",
        },
        {
            id: "app-dialog-update-installing",
            title: "AppDialog / update installing",
            listTitle: "App / update installing",
            section: "Dialogs",
            description: "Shown while the app downloads the new build and hands it to the Roku developer installer.",
            component: "appDialog",
        },
        {
            id: "app-dialog-update-failed",
            title: "AppDialog / update failed",
            listTitle: "App / update failed",
            section: "Dialogs",
            description: "Shown when the download or the developer installer fails; the old build stays installed.",
            component: "appDialog",
        },
        {
            id: "delete-dialog-short",
            title: "DeleteFileDialog / short file",
            listTitle: "Delete / short",
            section: "Dialogs",
            description: "Delete confirmation with a normal filename and Cancel focused by default.",
            component: "deleteDialog",
        },
        {
            id: "delete-dialog-long",
            title: "DeleteFileDialog / long file",
            listTitle: "Delete / long",
            section: "Dialogs",
            description: "Long filename wrap check.",
            component: "deleteDialog",
        },
        {
            id: "file-options-play-with",
            title: "DeleteFileDialog / play with",
            listTitle: "File options / play with",
            section: "Dialogs",
            description: "Options on a video file: Play with the other method for this play only, Delete, Cancel.",
            component: "deleteDialog",
        },
        {
            id: "continue-watching",
            title: "ContinueWatchingPrompt",
            listTitle: "Continue",
            section: "Playback",
            description: "Resume/start-over modal with Continue focused.",
            component: "continueWatching",
        },
        {
            id: "continue-watching-beginning",
            title: "ContinueWatchingPrompt / beginning",
            listTitle: "Continue / start",
            section: "Playback",
            description: "Same modal with Start from the beginning focused.",
            component: "continueWatching",
        },
        {
            id: "choice-dialog-played-after",
            title: "ChoiceDialog / Mark as played after",
            listTitle: "Choices / played after",
            section: "Dialogs",
            description: "Mark as played after choices with 90% selected and focused.",
            component: "choiceDialog",
        },
        {
            id: "track-menu-audio",
            title: "TrackMenu / audio",
            listTitle: "Tracks / audio",
            section: "Playback",
            description: "Audio track selection menu with a selected track marker.",
            component: "trackMenu",
        },
        {
            id: "track-menu-subtitles",
            title: "TrackMenu / subtitles",
            listTitle: "Tracks / subtitles",
            section: "Playback",
            description: "Subtitle track selection menu with Off plus language options.",
            component: "trackMenu",
        },
        {
            id: "track-menu-subtitles-scroll",
            title: "TrackMenu / subtitles scroll",
            listTitle: "Tracks / scroll",
            section: "Playback",
            description: "Subtitle menu overflow state with top and bottom scroll separators.",
            component: "trackMenu",
        },
        {
            id: "track-menu-speed",
            title: "TrackMenu / playback speed",
            listTitle: "Tracks / speed",
            section: "Playback",
            description: "Playback speed selection menu with the current rate selected.",
            component: "trackMenu",
        },
        {
            id: "conversion-status-converting",
            title: "VideoConversionStatus / converting",
            listTitle: "Conversion",
            section: "Playback",
            description: "Preparing video panel with filename, progress, status, and cancel action.",
            component: "conversionStatus",
        },
        {
            id: "conversion-status-error",
            title: "VideoConversionStatus / error",
            listTitle: "Conversion / error",
            section: "Playback",
            description: "Conversion failure state with Retry action.",
            component: "conversionStatus",
        },
        {
            id: "list-item-generic",
            title: "ListItem",
            listTitle: "Rows / generic",
            section: "Rows",
            description: "Home and Settings style rows with icon, title, and secondary value.",
            component: "listItem",
        },
        {
            id: "settings-playback-standard",
            title: "Settings / Playback method Standard",
            listTitle: "Settings / Standard",
            section: "Rows",
            description: "Playback method row on Standard: value plus the one-line hint at full Settings width.",
            component: "listItem",
        },
        {
            id: "settings-played-after",
            title: "Settings / Mark as played after",
            listTitle: "Settings / played after",
            section: "Rows",
            description: "Mark as played after row under Playback method, focused on 90%.",
            component: "listItem",
        },
        {
            id: "settings-playback-direct",
            title: "Settings / Playback method Direct play",
            listTitle: "Settings / Direct play",
            section: "Rows",
            description: "Playback method row on Direct play: the longest hint must fit on one line.",
            component: "listItem",
        },
        {
            id: "list-item-files",
            title: "FileListItem",
            listTitle: "Rows / files",
            section: "Rows",
            description: "Files list rows with file type icons, metadata, played and started marks for video and audio, and loading state.",
            component: "listItem",
        },
        {
            id: "list-item-file-watched-focused",
            title: "FileListItem / watched focused",
            listTitle: "Rows / watched",
            section: "Rows",
            description: "Focused file row with the played eye inset from the trailing edge.",
            component: "listItem",
        },
        {
            id: "list-item-file-loading-focused",
            title: "FileListItem / loading focused",
            listTitle: "Rows / loading",
            section: "Rows",
            description: "Focused file row with the loading spinner inset from the trailing edge.",
            component: "listItem",
        },
        {
            id: "list-item-history",
            title: "HistoryListItem",
            listTitle: "Rows / history",
            section: "Rows",
            description: "History event rows with event-specific icon, title, metadata, and loading state.",
            component: "listItem",
        },
        {
            id: "account-notice-owner",
            title: "AccountNotice / owner",
            listTitle: "Notice / owner",
            section: "Account",
            description: "Home banner for a deactivated owner account with the file deletion countdown.",
            component: "accountNotice",
        },
        {
            id: "account-notice-family",
            title: "AccountNotice / family member",
            listTitle: "Notice / family",
            section: "Account",
            description: "Home banner for a family member whose family plan is no longer active.",
            component: "accountNotice",
        },
        {
            id: "app-dialog-account-inactive",
            title: "AppDialog / inactive account",
            listTitle: "Notice / playback",
            section: "Account",
            description: "Playback failure on a deactivated owner account: the account state replaces the generic error.",
            component: "appDialog",
        },
        {
            id: "auth-awaiting",
            title: "AuthScreen / waiting",
            listTitle: "Auth / waiting",
            section: "Screens",
            description: "Sign-in screen with a live code: QR beside the code tiles, waiting for approval.",
            component: "authScreen",
        },
        {
            id: "auth-requesting",
            title: "AuthScreen / getting a code",
            listTitle: "Auth / requesting",
            section: "Screens",
            description: "Sign-in screen before the code arrives: empty tiles, blank dimmed QR card, disabled button.",
            component: "authScreen",
        },
        {
            id: "auth-expired",
            title: "AuthScreen / code expired",
            listTitle: "Auth / expired",
            section: "Screens",
            description: "Expired code: the QR is cleared, tiles dim, and Get a new code takes focus.",
            component: "authScreen",
        },
        {
            id: "auth-failed",
            title: "AuthScreen / network failure",
            listTitle: "Auth / failed",
            section: "Screens",
            description: "Code request failed: the status wraps to two lines and manual entry stays usable.",
            component: "authScreen",
        },
    ]

    m.storyList.observeField("itemFocused", "onStoryFocused")
    m.storyList.observeField("itemSelected", "onStorySelected")
    renderStoryList()
    if m.top.story <> invalid and m.top.story <> ""
        selectStoryById(m.top.story, true)
    else
        selectStoryById("", false)
    end if
end sub

sub applyLabStyle()
    setDialogNodeColor(m.background, "appBackground")
    setDialogNodeColor(m.title, "text")
    setDialogNodeColor(m.subtitle, "textMuted")
    setDialogNodeColor(m.listDivider, "border")
    setDialogNodeColor(m.listStorySection, "textMuted")
    setDialogNodeColor(m.listStoryTitle, "text")
    setDialogNodeColor(m.listStoryDescription, "textMuted")
    setDialogNodeColor(m.storySection, "textMuted")
    setDialogNodeColor(m.storyTitle, "text")
    setDialogNodeColor(m.storyDescription, "textMuted")
end sub

sub onStoryLaunchArgChange()
    if m.stories = invalid
        m.pendingStoryId = m.top.story
        return
    end if

    selectStoryById(m.top.story, true)
end sub

sub renderStoryList()
    content = createObject("roSGNode", "ContentNode")
    m.storyRows = []
    lastSection = ""

    for i = 0 to m.stories.count() - 1
        story = m.stories[i]
        if story.section <> lastSection
            sectionItem = content.createChild("LabStoryListItemData")
            sectionItem.title = story.section
            sectionItem.section = story.section
            sectionItem.isSection = true
            m.storyRows.push({
                isSection: true,
                section: story.section,
                storyIndex: -1,
            })
            lastSection = story.section
        end if

        item = content.createChild("LabStoryListItemData")
        item.title = story.listTitle
        item.section = story.section
        item.storyId = story.id
        item.storyIndex = i
        item.isSection = false
        m.storyRows.push({
            isSection: false,
            section: story.section,
            storyIndex: i,
        })
    end for

    m.storyList.content = content
end sub

sub selectStoryById(storyId as string, openDetail = false)
    if storyId = invalid or storyId = ""
        storyId = m.pendingStoryId
    end if

    selectedStoryIndex = 0
    if storyId <> invalid and storyId <> ""
        for i = 0 to m.stories.count() - 1
            if m.stories[i].id = storyId
                selectedStoryIndex = i
                exit for
            end if
        end for
    end if

    selectedRowIndex = findRowIndexForStoryIndex(selectedStoryIndex)
    m.focusedStoryRowIndex = selectedRowIndex
    m.currentStoryIndex = selectedStoryIndex
    m.storyList.jumpToItem = selectedRowIndex

    if openDetail
        renderStory(selectedStoryIndex)
    else
        updateListStoryDetails(selectedStoryIndex)
        showListMode()
    end if
end sub

sub onStoryFocused(obj)
    renderStoryForRow(obj.getData(), false)
end sub

sub onStorySelected(obj)
    renderStoryForRow(obj.getData(), true)
end sub

sub renderStoryForRow(rowIndex as integer, openDetail = false)
    if m.storyRows = invalid or rowIndex < 0 or rowIndex >= m.storyRows.count()
        return
    end if

    row = m.storyRows[rowIndex]
    if row.isSection
        nextRowIndex = getNearestStoryRowIndex(rowIndex)
        if nextRowIndex <> rowIndex
            m.storyList.jumpToItem = nextRowIndex
            renderStoryForRow(nextRowIndex, openDetail)
        end if
        return
    end if

    m.focusedStoryRowIndex = rowIndex
    m.currentStoryIndex = row.storyIndex
    updateListStoryDetails(row.storyIndex)

    if openDetail
        renderStory(row.storyIndex)
    end if
end sub

function getNearestStoryRowIndex(rowIndex as integer) as integer
    direction = 1
    if m.focusedStoryRowIndex >= 0 and rowIndex < m.focusedStoryRowIndex
        direction = -1
    end if

    nextIndex = findStoryRowIndex(rowIndex, direction)
    if nextIndex >= 0
        return nextIndex
    end if

    nextIndex = findStoryRowIndex(rowIndex, -direction)
    if nextIndex >= 0
        return nextIndex
    end if

    return rowIndex
end function

function findStoryRowIndex(rowIndex as integer, direction as integer) as integer
    i = rowIndex + direction
    while i >= 0 and i < m.storyRows.count()
        if not m.storyRows[i].isSection
            return i
        end if
        i = i + direction
    end while

    return -1
end function

function findRowIndexForStoryIndex(storyIndex as integer) as integer
    if m.storyRows = invalid
        return 0
    end if

    for i = 0 to m.storyRows.count() - 1
        row = m.storyRows[i]
        if not row.isSection and row.storyIndex = storyIndex
            return i
        end if
    end for

    return 0
end function

sub updateListStoryDetails(index as integer)
    if index < 0 or index >= m.stories.count()
        return
    end if

    story = m.stories[index]
    m.listStorySection.text = UCase(story.section)
    m.listStoryTitle.text = story.title
    m.listStoryDescription.text = story.description
    m.storySection.text = UCase(story.section)
    m.storyTitle.text = story.title
    m.storyDescription.text = story.description
end sub

sub showListMode()
    m.viewMode = "list"
    m.listView.visible = true
    m.detailView.visible = false
    clearPreviewHost()
    m.storyList.setFocus(true)
end sub

sub showDetailMode()
    m.viewMode = "detail"
    m.listView.visible = false
    m.detailView.visible = true
    m.top.setFocus(true)
end sub

sub renderStory(index as integer)
    if index < 0 or index >= m.stories.count()
        return
    end if

    m.currentStoryIndex = index
    updateListStoryDetails(index)
    story = m.stories[index]
    m.currentStoryId = story.id
    showDetailMode()
    hideStories()

    if story.id = "typography-gt-america"
        renderTypographyStory()
    else if story.id = "screen-header"
        renderScreenHeaderStory()
    else if story.id = "auth-awaiting"
        renderAuthScreenStory({ phase: "awaiting", code: "VOGJBC", qrUri: "pkg:/components/lab/auth-qr.png" })
    else if story.id = "auth-requesting"
        renderAuthScreenStory({ phase: "requesting" })
    else if story.id = "auth-expired"
        renderAuthScreenStory({ phase: "expired", code: "VOGJBC" })
    else if story.id = "auth-failed"
        renderAuthScreenStory({ phase: "failed", failureMessage: "Can’t connect to put.io right now. Check the network, then get a new code." })
    else if story.id = "app-dialog-empty"
        renderAppDialogStory("Exit put.io?", "", ["OK", "Cancel"], 1)
    else if story.id = "app-dialog-message"
        renderAppDialogStory("Settings not saved", "Playback method could not be saved. Please try again.", ["OK"], 0)
    else if story.id = "app-dialog-playback-error"
        renderPlaybackErrorStory("playback_stopped", "hls", "hls")
    else if story.id = "app-dialog-cant-play-not-ready"
        renderUnplayableStory("not_ready", "file")
    else if story.id = "app-dialog-cant-play-playback-issue"
        renderUnplayableStory("playback_issue", "file")
    else if story.id = "app-dialog-cant-play-container"
        renderUnplayableStory("container_unsupported", "file")
    else if story.id = "app-dialog-cant-play-video"
        renderUnplayableStory("video_unsupported", "file")
    else if story.id = "app-dialog-cant-play-audio"
        renderUnplayableStory("audio_unsupported", "file")
    else if story.id = "app-dialog-cant-play-decoder-error"
        renderUnplayableStory("decoder_error", "file")
    else if story.id = "app-dialog-cant-play-standard"
        renderPlaybackErrorStory("container_unsupported", "hls", "hls")
    else if story.id = "app-dialog-cant-play-standard-decoder"
        renderPlaybackErrorStory("decoder_error", "hls", "hls")
    else if story.id = "app-dialog-connection-lost"
        renderPlaybackErrorStory("connection_lost", "file", "original")
    else if story.id = "app-dialog-conversion-failed"
        renderUnplayableStory("conversion_failed", "file")
    else if story.id = "app-dialog-link-expired"
        renderPlaybackErrorStory("link_expired", "file", "original")
    else if story.id = "app-dialog-update"
        renderAppDialogStory(buildUpdateDialogTitle(), buildUpdateDialogMessage("2.21.0"), buildUpdateDialogButtons(), 0)
    else if story.id = "app-dialog-update-installing"
        renderAppDialogStory(buildUpdateInstallingTitle(), buildUpdateInstallingMessage("2.21.0"), ["OK"], 0)
    else if story.id = "app-dialog-update-failed"
        renderAppDialogStory(buildUpdateFailedTitle(), buildUpdateFailedMessage("2.21.0"), ["OK"], 0)
    else if story.id = "delete-dialog-short"
        renderDeleteDialogStory("Sintel.mp4")
    else if story.id = "delete-dialog-long"
        renderDeleteDialogStory("codex_sdk_sharing_parent_1778935120168_super_long_filename_that_should_wrap_without_becoming_a_giant_modal.mkv")
    else if story.id = "file-options-play-with"
        renderDeleteDialogStory("Sintel.2010.2160p.HEVC.mkv", "Play with " + getPlaybackMethodLabel("file"))
    else if story.id = "continue-watching"
        renderContinueWatchingStory(0)
    else if story.id = "continue-watching-beginning"
        renderContinueWatchingStory(1)
    else if story.id = "track-menu-audio"
        renderTrackMenuStory("Audio tracks", getAudioTrackMenuItems(), 1)
    else if story.id = "track-menu-subtitles"
        renderTrackMenuStory("Subtitles", getSubtitleTrackMenuItems(), 0)
    else if story.id = "track-menu-subtitles-scroll"
        renderTrackMenuStory("Subtitles", getSubtitleOverflowTrackMenuItems(), 8)
    else if story.id = "choice-dialog-played-after"
        renderPlayedAfterChoiceDialogStory()
    else if story.id = "settings-played-after"
        renderSettingsPlayedAfterStory()
    else if story.id = "track-menu-speed"
        renderTrackMenuStory("Playback speed", getPlaybackSpeedMenuItems(), 3)
    else if story.id = "conversion-status-converting"
        renderConversionStatusStory("converting")
    else if story.id = "conversion-status-error"
        renderConversionStatusStory("error")
    else if story.id = "list-item-generic"
        renderGenericListItemStory()
    else if story.id = "settings-playback-standard"
        renderSettingsPlaybackMethodStory("hls")
    else if story.id = "settings-playback-direct"
        renderSettingsPlaybackMethodStory("file")
    else if story.id = "list-item-files"
        renderFileListItemStory()
    else if story.id = "list-item-file-watched-focused"
        renderFocusedFileListItemStory("watched")
    else if story.id = "list-item-file-loading-focused"
        renderFocusedFileListItemStory("loading")
    else if story.id = "list-item-history"
        renderHistoryListItemStory()
    else if story.id = "account-notice-owner"
        renderAccountNoticeStory(getLabInactiveAccountNotice(false))
    else if story.id = "account-notice-family"
        renderAccountNoticeStory(getLabInactiveAccountNotice(true))
    else if story.id = "app-dialog-account-inactive"
        notice = getLabInactiveAccountNotice(false)
        renderAppDialogStory(notice.title, notice.message, ["OK"], 0)
    end if

end sub

sub hideStories()
    clearPreviewHost()
end sub

sub clearPreviewHost()
    while m.previewHost.getChildCount() > 0
        child = m.previewHost.getChild(0)
        m.previewHost.removeChild(child)
    end while

    m.currentPreview = invalid
end sub

sub addPreviewNode(node as object, translation as object, allowFocus = false)
    if translation <> invalid
        node.translation = translation
    end if

    node.visible = true
    m.previewHost.appendChild(node)
    m.currentPreview = node

    if not allowFocus
        disablePreviewFocus(node)
    end if
end sub

sub disablePreviewFocus(node as object)
    if node <> invalid and node.hasField("focusable")
        node.focusable = false
    end if
end sub

sub renderAuthScreenStory(preview as object)
    screen = createObject("roSGNode", "AuthScreen")
    screen.preview = preview
    addPreviewNode(screen, [0, 0])
end sub

sub renderAppDialogStory(title as string, message as string, buttons as object, defaultButton as integer)
    dialog = createObject("roSGNode", "AppDialog")
    dialog.close = false
    dialog.title = title
    dialog.message = message
    dialog.buttons = buttons
    dialog.defaultButton = defaultButton
    addPreviewNode(dialog, m.dialogPreviewTranslation)
end sub

sub renderPlaybackErrorStory(reason as string, method as string, source as dynamic)
    buttons = getPlaybackErrorDialogButtons(getPlaybackErrorDialogActions(reason, method))
    renderAppDialogStory(buildPlaybackErrorDialogTitle(reason), buildPlaybackErrorDialogMessage(reason, source), buttons, 0)
end sub

sub renderUnplayableStory(reason as string, method as string)
    buttons = getPlaybackErrorDialogButtons(getPlaybackErrorDialogActions(reason, method))
    renderAppDialogStory(buildPlaybackErrorDialogTitle(reason), buildUnplayableDialogMessage(reason, method), buttons, 0)
end sub

sub renderDeleteDialogStory(fileName as string, playWithLabel = "" as string)
    dialog = createObject("roSGNode", "DeleteFileDialog")
    dialog.playWithLabel = playWithLabel
    dialog.file = {
        id: 1001,
        name: fileName,
    }
    addPreviewNode(dialog, m.dialogPreviewTranslation)
end sub

sub renderContinueWatchingStory(focusedButton as integer)
    prompt = createObject("roSGNode", "ContinueWatchingPrompt")
    prompt.fileName = "Sintel.mp4"
    prompt.duration = 888
    prompt.startFrom = 366
    prompt.focusedButton = focusedButton
    addPreviewNode(prompt, m.dialogPreviewTranslation)
end sub

sub renderTrackMenuStory(title as string, items as object, focusedIndex as integer)
    trackMenu = createObject("roSGNode", "TrackMenu")
    trackMenu.title = title
    trackMenu.items = items
    trackMenu.focusedIndex = focusedIndex
    addPreviewNode(trackMenu, m.dialogPreviewTranslation)
end sub

sub renderPlayedAfterChoiceDialogStory()
    labels = []
    for each percent in playedThresholdChoices()
        labels.push(getPlayedThresholdChoiceLabel(percent))
    end for

    dialog = createObject("roSGNode", "ChoiceDialog")
    dialog.title = "Mark as played after"
    dialog.message = "Videos and audio count as played once you pass this point."
    dialog.items = labels
    dialog.selectedIndex = 2
    addPreviewNode(dialog, m.dialogPreviewTranslation)
end sub

sub renderSettingsPlayedAfterStory()
    content = createObject("roSGNode", "ContentNode")
    mediaFilter = addSettingsListItem(content, "media-filter", "Only Show Media Files", "", "")
    mediaFilter.toggle = "off"
    history = addSettingsListItem(content, "history", "Keep populating the history page with your activities", "", "")
    history.toggle = "on"
    addSettingsListItem(content, "file-video", "Playback method", getPlaybackMethodLabel("hls"), getPlaybackMethodHint("hls"))
    addSettingsListItem(content, "eye", "Mark as played after", getPlayedThresholdLabel(defaultPlayedThresholdPercent()), "")
    addSettingsListItem(content, "info", "Version", "2.22.0", "")
    addSettingsListItem(content, "settings", "Device", "Roku Ultra (4802X)  |  Roku OS 14.1.4", "")

    list = createObject("roSGNode", "MarkupList")
    list.itemComponentName = "ListItem"
    applySettingsListLayout(list)
    list.numRows = 6
    list.content = content
    list.jumpToItem = 3
    addPreviewNode(list, invalid, true)
end sub

sub renderConversionStatusStory(previewMode as string)
    conversionStatus = createObject("roSGNode", "VideoConversionStatus")
    addPreviewNode(conversionStatus, m.dialogPreviewTranslation)
    conversionStatus.control = "stop"
    conversionStatus.fileId = 1001
    conversionStatus.fileName = "Sintel.2010.1080p.BluRay.x264.mp4"
    conversionStatus.previewMode = previewMode
end sub

function getLabInactiveAccountNotice(isSubAccount as boolean) as object
    labDeletionDays = 14
    now = createObject("roDateTime")
    deleteAt = createObject("roDateTime")
    deleteAt.fromSeconds(now.asSeconds() + labDeletionDays * 86400)

    return buildAccountNotice({
        account_status: "inactive",
        is_sub_account: isSubAccount,
        files_will_be_deleted_at: deleteAt.toISOString(),
    }, now.asSeconds())
end function

sub renderAccountNoticeStory(notice as object)
    accountNotice = createObject("roSGNode", "AccountNotice")
    accountNotice.titleText = notice.title
    accountNotice.messageText = notice.message
    addPreviewNode(accountNotice, [uiPageMargin(), 189])
end sub

sub renderGenericListItemStory()
    content = createObject("roSGNode", "ContentNode")
    addGenericListItem(content, "file-folder", "Files", "Browse your put.io files", "")
    addGenericListItem(content, "search", "Search", "Find media by name", "")
    addGenericListItem(content, "history", "History", "Enabled", "right")
    addGenericListItem(content, "settings", "Settings", "Playback method: Direct play", "right")

    list = createPreviewMarkupList("ListItem")
    list.content = content
    list.jumpToItem = 0
    addPreviewNode(list, invalid, true)
end sub

sub renderSettingsPlaybackMethodStory(method as string)
    content = createObject("roSGNode", "ContentNode")
    mediaFilter = addSettingsListItem(content, "media-filter", "Only Show Media Files", "", "")
    mediaFilter.toggle = "off"
    history = addSettingsListItem(content, "history", "Keep populating the history page with your activities", "", "")
    history.toggle = "on"
    addSettingsListItem(content, "file-video", "Playback method", getPlaybackMethodLabel(method), getPlaybackMethodHint(method))
    addSettingsListItem(content, "info", "Version", "2.22.0", "")

    list = createObject("roSGNode", "MarkupList")
    list.itemComponentName = "ListItem"
    applySettingsListLayout(list)
    list.numRows = 4
    list.content = content
    list.jumpToItem = 2
    addPreviewNode(list, invalid, true)
end sub

function addSettingsListItem(content as object, iconName as string, title as string, value as string, hint as string) as object
    item = content.createChild("ListItemData")
    item.iconName = iconName
    item.title = title
    item.description = value
    item.hint = hint
    item.valueAlign = "right"
    return item
end function

sub renderFileListItemStory()
    content = createObject("roSGNode", "ContentNode")
    addFileListItem(content, "Sintel.mp4", "VIDEO", 734003200, "2026-05-18T18:42:00Z", 1, false)
    addFileListItem(content, "Big Buck Bunny.mp4", "VIDEO", 276134947, "2026-05-18T12:10:00Z", 300, false)
    addFileListItem(content, "Tears of Steel.mkv", "VIDEO", 581000000, "2026-05-17T20:00:00Z", 0, false)
    addFileListItem(content, "Camera Uploads", "FOLDER", 0, "2026-05-17T15:14:00Z", 0, false)
    addFileListItem(content, "Roadtrip Mix.flac", "AUDIO", 119537664, "2026-05-15T09:05:00Z", 1, false)
    addFileListItem(content, "Morning Podcast.mp3", "AUDIO", 48234496, "2026-05-14T07:30:00Z", 300, false)
    addFileListItem(content, "Field Recording.wav", "AUDIO", 30408704, "2026-05-13T16:45:00Z", 0, false)
    addFileListItem(content, "Still loading metadata.mkv", "VIDEO", 0, "2026-05-12T21:30:00Z", 0, true)

    list = createPreviewMarkupList("FileListItem")
    list.content = content
    list.jumpToItem = 0
    addPreviewNode(list, invalid, true)
end sub

sub renderFocusedFileListItemStory(state as string)
    isLoading = state = "loading"
    startFrom = 1
    fileName = "Sintel.mp4"

    if isLoading
        startFrom = 0
        fileName = "Still loading metadata.mkv"
    end if

    item = createObject("roSGNode", "FileListItemData")
    item.file = {
        id: 1001,
        name: fileName,
        file_type: "VIDEO",
        size: 734003200,
        created_at: "2026-05-18T18:42:00Z",
        start_from: startFrom,
    }
    item.isLoading = isLoading
    item.rowWidth = 1240

    fileListItem = createObject("roSGNode", "FileListItem")
    fileListItem.translation = m.rowPreviewTranslation
    addPreviewNode(fileListItem, invalid, true)
    fileListItem.itemContent = item
    fileListItem.itemHasFocus = true
end sub

sub renderHistoryListItemStory()
    content = createObject("roSGNode", "ContentNode")
    addHistoryListItem(content, {
        type: "upload",
        file_name: "Sintel.mp4",
        file_size: 734003200,
        created_at: "2026-05-18T18:42:00Z",
    }, false)
    addHistoryListItem(content, {
        type: "transfer_completed",
        transfer_name: "Planet Earth II S01E01",
        transfer_size: 1073741824,
        created_at: "2026-05-17T12:20:00Z",
    }, false)
    addHistoryListItem(content, {
        type: "file_shared",
        file_name: "Family Photos.zip",
        sharing_user_name: "Ayse",
        created_at: "2026-05-16T08:10:00Z",
    }, false)
    addHistoryListItem(content, {
        type: "transfer_error",
        transfer_name: "Ubuntu archive mirror",
        created_at: "2026-05-15T22:30:00Z",
    }, true)

    list = createPreviewMarkupList("HistoryListItem")
    list.content = content
    list.jumpToItem = 0
    addPreviewNode(list, invalid, true)
end sub

sub renderTypographyStory()
    group = createObject("roSGNode", "Group")

    ' GT America's x-height is 50% of its em against a 71% cap height, which reads smaller
    ' than the Roku system font at an identical pixel size. Each row renders the built-in
    ' face beside GT America at that same size and at one and two 3px grid steps up, so a
    ' single screenshot settles the whole scale instead of guessing per role.
    columnX = [290, 655, 1020, 1385]
    columnWidth = 360
    headers = ["SYSTEM (today)", "GT AMERICA", "GT +3px", "GT +6px"]
    for index = 0 to 3
        group.appendChild(makeTypeLabel(headers[index], "font:SmallBoldSystemFont", [columnX[index], 0], columnWidth, "primary"))
    end for

    ' Without the licensed faces bundled the three GT columns render the system font, which
    ' would make this screenshot look like a passing A/B. Say so on screen rather than let a
    ' calibration capture silently compare a face against itself.
    if not buildConfigBrandFontsAvailable()
        group.appendChild(makeTypeLabel("NO BRAND FONTS IN THIS BUILD - GT columns are the system font. Run pnpm roku fonts-setup.", "font:SmallBoldSystemFont", [0, 570], 1700, "danger"))
    end if

    rows = [
        { role: "h1", sys: "font:LargeBoldSystemFont", weight: "bold", text: "Your Files" },
        { role: "h2", sys: "font:MediumBoldSystemFont", weight: "medium", text: "Your Files" },
        { role: "body", sys: "font:MediumSystemFont", weight: "regular", text: "Delete this file?" },
        { role: "small", sys: "font:SmallSystemFont", weight: "regular", text: "1.4 GB - May 16" },
        { role: "label", sys: "font:SmallBoldSystemFont", weight: "medium", text: "15" },
        { role: "caption", sys: "font:SmallestSystemFont", weight: "regular", text: "1.4 GB - May 16" },
        { role: "türkçe", sys: "font:MediumSystemFont", weight: "regular", text: "Ayşe'nin Düğünü İĞŞ" },
        ' GT America Standard carries 523 codepoints: Latin, Turkish and accented Latin only.
        ' File names are user content and routinely are not Latin, so this row shows what the
        ' brand face does with scripts it has no glyphs for, beside the built-in that covers them.
        { role: "кириллица", sys: "font:MediumSystemFont", weight: "regular", text: "Аватар 2009.mkv" },
        { role: "日本語", sys: "font:MediumSystemFont", weight: "regular", text: "千と千尋の神隠し.mkv" },
    ]

    print "--- typography calibration (authored FHD px) ---"
    y = 54
    for each row in rows
        base = systemFontSize(row.sys)
        print "  "; row.role; " <- "; row.sys; " size="; base

        group.appendChild(makeTypeLabel(row.role + "  " + Str(base).Trim() + "px", "font:SmallSystemFont", [0, y + 6], 270, "textMuted"))
        group.appendChild(makeTypeLabel(row.text, row.sys, [columnX[0], y], columnWidth, "text"))
        group.appendChild(makeGtLabel(row.text, row.weight, base, [columnX[1], y], columnWidth))
        group.appendChild(makeGtLabel(row.text, row.weight, base + 3, [columnX[2], y], columnWidth))
        group.appendChild(makeGtLabel(row.text, row.weight, base + 6, [columnX[3], y], columnWidth))

        y = y + base + 48
    end for

    addPreviewNode(group, [110, 48])
end sub

sub renderScreenHeaderStory()
    ' Instantiated from markup rather than assigned field by field, so this exercises the
    ' same XML-attribute path the eight real screens use. A long folder name plus an active
    ' options affordance is the case that pushes title and options together; Files sets its
    ' title from the folder name, so it is realistic.
    preview = createObject("roSGNode", "LabScreenHeaderPreview")

    ' Rendered at its real screen position so the logo, divider and title relationship is
    ' judged exactly as it appears on a screen rather than inside the preview area.
    addPreviewNode(preview, [0, 0])
end sub

function systemFontSize(fontUri as string) as integer
    probe = createObject("roSGNode", "Label")
    probe.font = fontUri
    if probe.font <> invalid and probe.font.size <> invalid
        return probe.font.size
    end if

    return 0
end function

function makeTypeLabel(text as string, fontUri as string, translation as object, width as integer, colorToken as string) as object
    label = createObject("roSGNode", "Label")
    label.text = text
    label.font = fontUri
    label.width = width
    label.translation = translation
    setDialogNodeColor(label, colorToken)
    return label
end function

function makeGtLabel(text as string, weight as string, size as integer, translation as object, width as integer) as object
    label = createObject("roSGNode", "Label")
    label.text = text
    label.font = makeGtFont(weight, size)
    label.width = width
    label.translation = translation
    setDialogNodeColor(label, "text")
    return label
end function

function makeGtFont(weight as string, size as integer) as object
    font = createObject("roSGNode", "Font")
    uri = "pkg:/fonts/gt-america-standard-regular.otf"
    if weight = "medium"
        uri = "pkg:/fonts/gt-america-standard-medium.otf"
    else if weight = "bold"
        uri = "pkg:/fonts/gt-america-standard-bold.otf"
    end if
    font.uri = uri
    font.size = size
    return font
end function

function createPreviewMarkupList(itemComponentName as string) as object
    list = createObject("roSGNode", "MarkupList")
    list.itemComponentName = itemComponentName
    list.translation = m.rowPreviewTranslation
    list.itemSize = [1240, 120]
    list.itemSpacing = [0, 30]
    list.drawFocusFeedback = false
    list.vertFocusAnimationStyle = "fixedFocus"
    list.numRows = 4

    return list
end function

sub addGenericListItem(content as object, iconName as string, title as string, description as string, valueAlign as string)
    item = content.createChild("ListItemData")
    item.iconName = iconName
    item.title = title
    item.description = description
    item.valueAlign = valueAlign
    item.rowWidth = 1240
end sub

sub addFileListItem(content as object, name as string, fileType as string, size as integer, createdAt as string, startFrom as integer, isLoading as boolean)
    item = content.createChild("FileListItemData")
    item.file = {
        id: content.getChildCount() + 1001,
        name: name,
        file_type: fileType,
        size: size,
        created_at: createdAt,
        start_from: startFrom,
    }
    item.isLoading = isLoading
    item.rowWidth = 1240
end sub

sub addHistoryListItem(content as object, event as object, isLoading as boolean)
    item = content.createChild("HistoryListItemData")
    item.event = event
    item.isLoading = isLoading
    item.rowWidth = 1240
end sub

function getAudioTrackMenuItems() as object
    return [
        { label: "English stereo", selected: false },
        { label: "Turkish stereo", selected: true },
        { label: "Japanese 5.1", selected: false },
        { label: "Commentary", selected: false },
    ]
end function

function getSubtitleTrackMenuItems() as object
    return [
        { label: "Off", selected: true },
        { label: "English", selected: false },
        { label: "Turkish", selected: false },
        { label: "German", selected: false },
        { label: "Spanish", selected: false },
    ]
end function

function getSubtitleOverflowTrackMenuItems() as object
    return [
        { label: "Off", selected: false },
        { label: "English", selected: false },
        { label: "Turkish", selected: true },
        { label: "German", selected: false },
        { label: "Spanish", selected: false },
        { label: "Portuguese", selected: false },
        { label: "French", selected: false },
        { label: "Italian", selected: false },
        { label: "Dutch", selected: false },
        { label: "Polish", selected: false },
    ]
end function

function getPlaybackSpeedMenuItems() as object
    return [
        { label: "0.25x", selected: false },
        { label: "0.5x", selected: false },
        { label: "0.75x", selected: false },
        { label: "1x", selected: true },
        { label: "1.25x", selected: false },
        { label: "1.5x", selected: false },
        { label: "1.75x", selected: false },
        { label: "2x", selected: false },
        { label: "2.5x", selected: false },
        { label: "3x", selected: false },
        { label: "3.5x", selected: false },
        { label: "4x", selected: false },
    ]
end function

function onKeyEvent(key as string, press as boolean) as boolean
    normalizedKey = normalizeKey(key)

    if m.viewMode = "list"
        if press = false
            return normalizedKey = "ok" or normalizedKey = "select" or normalizedKey = "right"
        end if

        if normalizedKey = "ok" or normalizedKey = "select" or normalizedKey = "right"
            renderStoryForRow(m.storyList.itemFocused, true)
            return true
        end if

        return false
    end if

    if press = false
        return normalizedKey = "back" or normalizedKey = "left" or normalizedKey = "info" or normalizedKey = "options" or normalizedKey = "ok" or normalizedKey = "select" or normalizedKey = "right"
    end if

    if normalizedKey = "back" or normalizedKey = "left" or normalizedKey = "info" or normalizedKey = "options"
        showListMode()
        return true
    else if normalizedKey = "ok" or normalizedKey = "select" or normalizedKey = "right"
        return focusStoryPreview()
    end if

    return false
end function

function focusStoryPreview() as boolean
    if m.currentStoryId = invalid or m.currentStoryId = ""
        return false
    end if

    if m.currentPreview = invalid
        return false
    end if

    if m.currentStoryId = "list-item-generic" or m.currentStoryId = "settings-playback-standard" or m.currentStoryId = "settings-playback-direct" or m.currentStoryId = "settings-played-after"
        m.currentPreview.setFocus(true)
        return true
    else if m.currentStoryId = "choice-dialog-played-after"
        m.currentPreview.setFocus(true)
        return true
    else if m.currentStoryId = "list-item-files"
        m.currentPreview.setFocus(true)
        return true
    else if m.currentStoryId = "list-item-file-watched-focused" or m.currentStoryId = "list-item-file-loading-focused"
        m.currentPreview.itemHasFocus = true
        return true
    else if m.currentStoryId = "list-item-history"
        m.currentPreview.setFocus(true)
        return true
    end if

    return false
end function
