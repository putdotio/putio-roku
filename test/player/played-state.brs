' Driver for played-state.test.ts, run by the @rokucommunity/brs interpreter.
function main() as string
    results = {}
    cases = driverCases()
    for each name in cases
        input = cases[name]
        if input.check = "sessionEnd"
            write = getSessionEndWrite(input.position, input.duration, input.threshold, input.ended = true, input.rewatching = true)
            if write = invalid
                results[name] = "none"
            else
                results[name] = write.time
            end if
        else if input.check = "state"
            results[name] = getPlaybackState(input.startFrom, input.threshold)
        else if input.check = "rowMark"
            mark = getFileRowPlaybackMark(input.fileType, input.startFrom, input.threshold)
            if mark = invalid
                results[name] = "none"
            else
                results[name] = mark
            end if
        else if input.check = "accountRowMark"
            m.global = { user: { settings: input.settings } }
            mark = getFileRowPlaybackMark(input.fileType, input.startFrom, getAccountRowPlayedThresholdPercent())
            if mark = invalid
                results[name] = "none"
            else
                results[name] = mark
            end if
        else if input.check = "resume"
            results[name] = getResumePosition(input.startFrom)
        else if input.check = "heal"
            results[name] = hasReachedPlayedThreshold(input.startFrom, input.duration, input.threshold)
        else if input.check = "threshold"
            results[name] = getPlayedThresholdPercent(input.settings)
        end if
    end for

    return formatJson(results)
end function
