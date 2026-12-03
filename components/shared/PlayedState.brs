' put.io start_from: 1 marks a video or audio file as played, and a larger value is a
' position in seconds. Players save no position under 5 seconds. Every put.io app shares this contract.
function playedStartFromValue() as integer
    return 1
end function

function minimumSavedPositionSeconds() as integer
    return 5
end function

function rewatchSaveFloorSeconds() as integer
    return 60
end function

function defaultPlayedThresholdPercent() as integer
    return 90
end function

function playedThresholdChoices() as object
    return [0, 80, 90, 95]
end function

function getPlayedThresholdPercent(settings) as integer
    if settings = invalid or settings.played_threshold_percent = invalid
        return defaultPlayedThresholdPercent()
    end if

    value = Int(settings.played_threshold_percent)
    if value < 0
        return 0
    else if value > 100
        return 100
    end if

    return value
end function

function getAccountPlayedThresholdPercent() as integer
    user = m.global.user
    if user = invalid
        return defaultPlayedThresholdPercent()
    end if

    return getPlayedThresholdPercent(user.settings)
end function

function getAccountRowPlayedThresholdPercent() as dynamic
    user = m.global.user
    if user = invalid or user.settings = invalid
        return invalid
    end if

    return user.settings.played_threshold_percent
end function

function getPlayedThresholdLabel(percent as integer) as string
    if percent = 0
        return "Any progress"
    end if

    return percent.toStr() + "%"
end function

function getPlayedThresholdChoiceLabel(percent as integer) as string
    label = getPlayedThresholdLabel(percent)
    if percent = defaultPlayedThresholdPercent()
        return label + " (default)"
    end if

    return label
end function

function isPlayableMediaFileType(fileType) as boolean
    return fileType = "VIDEO" or fileType = "AUDIO"
end function

function getPlaybackState(startFrom, thresholdPercent) as object
    if not isFiniteNumber(startFrom) or startFrom < playedStartFromValue()
        return { kind: "unplayed" }
    end if

    if startFrom = playedStartFromValue()
        return { kind: "played" }
    end if

    if isFiniteNumber(thresholdPercent) and thresholdPercent = 0
        return { kind: "played" }
    end if

    return { kind: "started", position: Int(startFrom) }
end function

function getFileRowPlaybackMark(fileType, startFrom, thresholdPercent) as dynamic
    if not isPlayableMediaFileType(fileType)
        return invalid
    end if

    icon = "eye"
    if fileType = "AUDIO"
        icon = "headphones"
    end if

    state = getPlaybackState(startFrom, thresholdPercent)
    if state.kind = "played"
        return { uri: "pkg:/images/icons/" + icon + ".png", opacity: 1.0, label: "Played" }
    else if state.kind = "started"
        return { uri: "pkg:/images/icons/" + icon + ".png", opacity: startedMarkOpacity(), label: "Started" }
    end if

    return invalid
end function

function startedMarkOpacity() as float
    return 0.55
end function

function isFiniteNumber(value) as boolean
    valueType = type(value)
    numericTypes = ["Integer", "roInt", "LongInteger", "roLongInteger", "Float", "roFloat", "Double", "roDouble"]
    isNumeric = false
    for each numericType in numericTypes
        if valueType = numericType
            isNumeric = true
        end if
    end for

    return isNumeric and value - value = 0
end function

function getResumePosition(startFrom) as integer
    if startFrom = invalid or startFrom < minimumSavedPositionSeconds()
        return 0
    end if

    return startFrom
end function

' Threshold 0 keeps resume working and threshold 100 is only reachable through the
' player's ended event, so neither marks a session played by position.
function hasReachedPlayedThreshold(position, duration, thresholdPercent as integer) as boolean
    if position = invalid or duration = invalid or duration <= 0
        return false
    end if

    if thresholdPercent <= 0 or thresholdPercent >= 100
        return false
    end if

    return position * 100 >= duration * thresholdPercent
end function

function getSessionEndWrite(position, duration, thresholdPercent as integer, ended as boolean, rewatching as boolean) as dynamic
    if ended or hasReachedPlayedThreshold(position, duration, thresholdPercent)
        return { kind: "set", time: playedStartFromValue() }
    end if

    if shouldSavePosition(position, rewatching)
        return { kind: "set", time: Int(position) }
    end if

    return invalid
end function

function shouldSavePosition(position, rewatching as boolean) as boolean
    if position = invalid or position < minimumSavedPositionSeconds()
        return false
    end if

    return rewatching = false or position >= rewatchSaveFloorSeconds()
end function
