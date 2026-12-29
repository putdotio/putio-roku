function main() as string
    cases = driverCases()
    results = {}
    for each name in cases
        m.global = { user: cases[name].user }
        m.activeRouteEntry = { route: { id: cases[name].screen } }
        results[name] = canRouteDeepLink()
    end for
    for each name in ["awaiting_config", "after_logout"]
        m.global = { user: cases[name].user }
        m.activeRouteEntry = { route: { id: cases[name].screen } }
        m.pendingDeepLink = invalid
        onDeepLink({ getData: movieLink })
        results[name + "_queued"] = m.pendingDeepLink
    end for
    return formatJson(results)
end function

function movieLink()
    return { contentID: "42", mediaType: "movie", startFrom: "continue" }
end function
