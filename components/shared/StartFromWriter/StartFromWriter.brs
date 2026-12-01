' put.io applies start-from writes in arrival order, so one app-wide thread sends them one at a time.
' It lives on m.global, so a write queued as the player screen closes still goes out after older ones.
sub init()
    m.top.functionName = "runStartFromWriter"
end sub

sub runStartFromWriter()
    port = createObject("roMessagePort")
    m.top.observeField("write", port)

    while true
        msg = wait(0, port)
        if type(msg) = "roSGNodeEvent"
            sendStartFromWrite(msg.getData())
        end if
    end while
end sub

sub sendStartFromWrite(write)
    if write = invalid or write.fileId = invalid or write.time = invalid
        return
    end if

    requestTimeoutMs = 10000
    port = createObject("roMessagePort")
    http = createObject("roUrlTransfer")
    http.setPort(port)
    http.setCertificatesFile("common:/certs/ca-bundle.crt")
    http.enableHostVerification(true)
    http.enablePeerVerification(true)
    http.initClientCertificates()

    storage = CreateObject("roRegistrySection", "userConfig")
    if storage.Exists("token")
        http.addHeader("Authorization", "token " + storage.Read("token"))
    end if

    http.addHeader("Content-Type", "application/json")
    http.setUrl(m.global.apiURL + "/files/" + write.fileId.toStr() + "/start-from/set")
    http.setRequest("POST")
    if http.asyncPostFromString(formatJSON({ time: write.time }))
        msg = wait(requestTimeoutMs, port)
        if msg = invalid
            http.asyncCancel()
        end if
    end if
end sub
