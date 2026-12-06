function sha256Hex(bytes as object) as string
    digest = CreateObject("roEVPDigest")
    digest.setup("sha256")
    return digest.process(bytes)
end function

function verifyUpdateSignature(keyPath as string, message as string, signatureBase64 as string) as boolean
    rsa = CreateObject("roRSA")
    if rsa.setPublicKey(keyPath) <> 1 or rsa.setDigestAlgorithm("sha256") = false
        return false
    end if

    messageBytes = CreateObject("roByteArray")
    messageBytes.fromAsciiString(message)
    digest = CreateObject("roByteArray")
    digest.fromHexString(sha256Hex(messageBytes))
    signature = CreateObject("roByteArray")
    signature.fromBase64String(signatureBase64)
    return rsa.verify(digest, signature) = 1
end function
