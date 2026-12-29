' Driver for playback-resolver.test.ts, run by the @rokucommunity/brs interpreter.
function main() as string
    results = {}
    cases = driverCases()
    for each name in cases
        input = cases[name]
        ctx = input.ctx
        if ctx <> invalid and ctx.probe <> invalid
            ctx.probe = createFakeDecoderProbe(ctx.probe)
        end if
        if input.sameSourceAs <> invalid
            plan = resolveSameSourcePlaybackPlan(input.file, input.sameSourceAs)
        else
            plan = resolvePlaybackPlan(input.file, input.method, ctx)
        end if
        if plan.action = "authorize" and input.beforePlay <> true
            plan = authorizePlaybackPlan(input.file, plan, ctx.apiUrl, ctx.downloadToken)
        end if
        results[name] = plan
    end for

    return formatJson(results)
end function
