function createUpdateVerificationEvent(reason as string, version as string) as object
    event = sentryCreateAnonymousEvent("update verification failed: " + reason, "warning")
    event.fingerprint = ["roku", "update_verification", reason]
    sentryAddTags(event, {
        telemetry_event: "update_verification_failure",
        update_failure: reason,
        update_version: version,
        roku_model: event.contexts.device.model,
        roku_os: event.contexts.os.version,
    })
    return event
end function
