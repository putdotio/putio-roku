sub requestDownloadToken()
    cancelDownloadToken()
    m.downloadTokenTask = createObject("roSGNode", "HttpTask")
    m.downloadTokenTask.observeField("response", "onDownloadTokenResponse")
    m.downloadTokenTask.url = "/account/info?download_token=1"
    m.downloadTokenTask.control = "RUN"
end sub

sub cancelDownloadToken()
    if m.downloadTokenTask <> invalid
        m.downloadTokenTask.unobserveField("response")
        m.downloadTokenTask.control = "stop"
        m.downloadTokenTask = invalid
    end if
end sub

sub onDownloadTokenResponse(event)
    if m.downloadTokenTask = invalid or not m.downloadTokenTask.isSameNode(event.getRoSGNode())
        return
    end if
    cancelDownloadToken()
    if m.top.visible
        onDownloadToken(readDownloadToken(parseJSON(event.getData()), m.global.user))
    end if
end sub

function readDownloadToken(data, user) as dynamic
    if type(data) <> "roAssociativeArray" or type(user) <> "roAssociativeArray"
        return invalid
    end if
    if type(data.info) <> "roAssociativeArray" or data.error_type <> invalid
        return invalid
    end if
    if user.user_id = invalid or data.info.user_id <> user.user_id
        return invalid
    end if
    token = data.info.download_token
    if type(token) <> "String" and type(token) <> "roString"
        return invalid
    end if
    if token.trim() = ""
        return invalid
    end if
    return token
end function
