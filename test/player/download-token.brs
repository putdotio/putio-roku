function main() as string
    cases = driverCases()
    results = {}
    for each name in cases
        results[name] = readDownloadToken(cases[name], { user_id: 7, download_token: "old" })
    end for
    return formatJson(results)
end function

sub onDownloadToken(token)
end sub
