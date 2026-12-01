' put.io start_from: 1 marks a video or audio file as played, 2 to 4 count as not started,
' and 5 or more is an in-progress position in seconds. Every put.io app shares this contract.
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

' Threshold 0 ("Any progress") only changes the eye: any saved position shows it.
function isPlayedStartFrom(startFrom, thresholdPercent as integer) as boolean
    if startFrom = invalid
        return false
    end if

    if startFrom = playedStartFromValue()
        return true
    end if

    return thresholdPercent = 0 and startFrom >= minimumSavedPositionSeconds()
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
