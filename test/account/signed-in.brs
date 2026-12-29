function main() as string
    cases = driverCases()
    results = {}
    for each name in cases
        m.global = cases[name]
        results[name] = isAuthenticated()
    end for
    return formatJson(results)
end function
