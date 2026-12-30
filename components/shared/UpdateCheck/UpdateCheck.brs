function getUpdateManifestUrl() as string
    return "https://roku.put.io/version.json"
end function

function parseAppVersion(value as dynamic) as dynamic
    if GetInterface(value, "ifString") = invalid
        return invalid
    end if

    parts = value.trim().split(".")
    if parts.count() <> 3
        return invalid
    end if

    numbers = []
    for each part in parts
        if part = "" or CreateObject("roRegex", "^\d+$", "").isMatch(part) = false
            return invalid
        end if
        numbers.push(part.toInt())
    end for

    return numbers
end function

function formatAppVersion(value as dynamic) as string
    numbers = parseAppVersion(value)
    if numbers = invalid
        return ""
    end if

    return numbers[0].toStr() + "." + numbers[1].toStr() + "." + numbers[2].toStr()
end function

function isNewerAppVersion(candidate as dynamic, current as dynamic) as boolean
    candidateNumbers = parseAppVersion(candidate)
    currentNumbers = parseAppVersion(current)
    if candidateNumbers = invalid or currentNumbers = invalid
        return false
    end if

    for i = 0 to 2
        if candidateNumbers[i] <> currentNumbers[i]
            return candidateNumbers[i] > currentNumbers[i]
        end if
    end for

    return false
end function

function readUpdateManifest(body as dynamic) as dynamic
    if GetInterface(body, "ifString") = invalid or body = ""
        return invalid
    end if

    data = ParseJson(body)
    if GetInterface(data, "ifAssociativeArray") = invalid
        return invalid
    end if

    version = formatAppVersion(data.version)
    if version = ""
        return invalid
    end if

    manifest = { version: version, sha256: "", signature: "" }
    if GetInterface(data.sha256, "ifString") <> invalid and CreateObject("roRegex", "^[0-9a-f]{64}$", "").isMatch(data.sha256)
        manifest.sha256 = data.sha256
    end if
    if GetInterface(data.signature, "ifString") <> invalid and CreateObject("roRegex", "^[A-Za-z0-9+/]+={0,2}$", "").isMatch(data.signature)
        manifest.signature = data.signature
    end if

    return manifest
end function

function getUpdatePublicKeyPaths() as object
    return [
        "pkg:/components/shared/UpdateCheck/update-signing-active.pem",
        "pkg:/components/shared/UpdateCheck/update-signing-backup.pem"
    ]
end function

function buildUpdateSignedMessage(version as string, sha256 as string) as string
    lf = chr(10)
    return "putio-roku-update-v1" + lf + version + lf + sha256 + lf
end function

function readUpdateManifestFailure(manifest as dynamic, verify as function) as string
    if manifest = invalid
        return "manifest"
    end if

    if manifest.sha256 = "" or manifest.signature = ""
        return "unsigned"
    end if

    message = buildUpdateSignedMessage(manifest.version, manifest.sha256)
    for each keyPath in getUpdatePublicKeyPaths()
        if verify(keyPath, message, manifest.signature)
            return ""
        end if
    end for

    return "signature"
end function

function shouldOfferAppUpdate(latest as dynamic, current as dynamic, dismissed as dynamic) as boolean
    ' Unversioned local builds can still request an update from Settings.
    if formatAppVersion(current) = "0.0.0"
        return false
    end if

    if isNewerAppVersion(latest, current) = false
        return false
    end if

    return formatAppVersion(latest) <> formatAppVersion(dismissed)
end function

function buildUpdateDialogTitle() as string
    return "Update available"
end function

function buildUpdateDialogMessage(latest as string) as string
    return "Version " + latest + " is out. Installing it takes a few seconds, then the app restarts."
end function

function buildUpdateDialogButtons() as object
    return ["Install now", "Later"]
end function

function getUpdatePackageUrl(version as string) as string
    return "https://roku.put.io/releases/v2/" + version + ".zip"
end function

function getDevInstallerUrl() as string
    return "http://127.0.0.1/plugin_install"
end function

function buildInstallerBodyHead(boundary as string) as string
    crlf = chr(13) + chr(10)
    quote = chr(34)
    head = "--" + boundary + crlf
    head = head + "Content-Disposition: form-data; name=" + quote + "mysubmit" + quote + crlf + crlf
    head = head + "Install" + crlf
    head = head + "--" + boundary + crlf
    head = head + "Content-Disposition: form-data; name=" + quote + "archive" + quote + "; filename=" + quote + "putio.zip" + quote + crlf
    head = head + "Content-Type: application/zip" + crlf + crlf
    return head
end function

function buildInstallerBodyTail(boundary as string) as string
    crlf = chr(13) + chr(10)
    return crlf + "--" + boundary + "--" + crlf
end function

function parseDigestChallenge(header as dynamic) as dynamic
    if GetInterface(header, "ifString") = invalid or lcase(left(header.trim(), 7)) <> "digest "
        return invalid
    end if

    quote = chr(34)
    challenge = {}
    for each name in ["realm", "nonce", "qop", "opaque"]
        match = CreateObject("roRegex", "[\s,]" + name + "=" + quote + "?([^" + quote + ",]*)", "i").match(" " + header.mid(7))
        if match.count() > 1
            challenge[name] = match[1]
        end if
    end for

    if challenge.realm = invalid or challenge.nonce = invalid
        return invalid
    end if

    return challenge
end function

function computeDigestResponse(md5 as function, username as string, password as string, method as string, uri as string, challenge as object, cnonce as string, nc as string) as string
    ha1 = md5(username + ":" + challenge.realm + ":" + password)
    ha2 = md5(method + ":" + uri)
    if challenge.qop = invalid
        return md5(ha1 + ":" + challenge.nonce + ":" + ha2)
    end if

    return md5(ha1 + ":" + challenge.nonce + ":" + nc + ":" + cnonce + ":auth:" + ha2)
end function

function buildDigestAuthorization(username as string, uri as string, challenge as object, response as string, cnonce as string, nc as string) as string
    quote = chr(34)
    header = "Digest username=" + quote + username + quote
    header = header + ", realm=" + quote + challenge.realm + quote
    header = header + ", nonce=" + quote + challenge.nonce + quote
    header = header + ", uri=" + quote + uri + quote
    header = header + ", response=" + quote + response + quote
    if challenge.qop <> invalid
        header = header + ", qop=auth, nc=" + nc + ", cnonce=" + quote + cnonce + quote
    end if
    if challenge.opaque <> invalid
        header = header + ", opaque=" + quote + challenge.opaque + quote
    end if

    return header
end function

function isZipArchive(bytes as object) as boolean
    if bytes.count() < 4
        return false
    end if

    return bytes[0] = &h50 and bytes[1] = &h4B and bytes[2] = &h03 and bytes[3] = &h04
end function

function readUpdatePackageFailure(bytes as object, expectedSha256 as string, sha256 as function) as string
    if isZipArchive(bytes) = false
        return "failed"
    end if

    if expectedSha256 = "" or lcase(sha256(bytes)) <> expectedSha256
        return "unverified"
    end if

    return ""
end function

function readInstallerStatus(responseCode as integer, body as dynamic) as string
    if responseCode = 401
        return "badPassword"
    end if

    if responseCode = 200 and GetInterface(body, "ifString") <> invalid and body.instr("Install Success") >= 0
        return "installed"
    end if

    return "failed"
end function

function buildUpdatePasswordTitle() as string
    return "Developer password"
end function

function buildUpdatePasswordMessage(retry as boolean) as object
    if retry
        return ["That password didn't work. Enter the one you set when you turned on developer mode."]
    end if

    return ["Enter the password you set when you turned on developer mode. This Roku keeps it for later updates."]
end function

function buildUpdateInstallingTitle() as string
    return "Installing update"
end function

function buildUpdateInstallingMessage(latest as string) as string
    return "Installing version " + latest + ". The app restarts when it's done."
end function

function buildUpdateFailedTitle() as string
    return "Update failed"
end function

function buildUpdateFailedMessage(latest as string) as string
    return "Version " + latest + " didn't install. Try again from Settings, or reinstall it with the steps at roku.put.io"
end function

function buildVersionDescription(current as string, latest as dynamic) as string
    if isNewerAppVersion(latest, current)
        return current + "  |  " + formatAppVersion(latest) + " available"
    end if

    return current
end function
