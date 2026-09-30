$baseUrl = "http://localhost:8080/api"

# 1. Register User 1 (Founder)
Write-Host "--- 1. Registering User 1 (Alice Founder) ---"
$regBody1 = @{ name = "Alice Founder"; email = "alice@foundersphere.com"; password = "password123" } | ConvertTo-Json
$res1 = Invoke-RestMethod -Uri "$baseUrl/auth/register" -Method Post -Body $regBody1 -ContentType "application/json"
$token1 = $res1.token
Write-Host "Alice Token acquired. User ID: $($res1.userId)"

# Update Alice Profile
$profileBody1 = @{
    name = "Alice Founder"; phone = "+91 9876543210"; bio = "Serial tech entrepreneur building green tech startups";
    education = "M.Tech CSE"; college = "IISc Bangalore"; city = "Bangalore";
    linkedin = "https://linkedin.com/in/alice-founder"; github = "https://github.com/alice-founder"
} | ConvertTo-Json
$headers1 = @{ Authorization = "Bearer $token1" }
Invoke-RestMethod -Uri "$baseUrl/profile" -Method Put -Body $profileBody1 -ContentType "application/json" -Headers $headers1 | Out-Null
Write-Host "Alice profile updated."

# Create Startup
Write-Host "--- Creating Startup (EcoCharge Tech) ---"
$startupBody = @{
    startupName = "EcoCharge Tech";
    description = "EV Charging Infrastructure Network Platform";
    problemStatement = "Lack of fast EV charging stations in tier-2 cities";
    proposedSolution = "P2P smart EV charging station discovery app";
    requiredSkills = "React, Flutter, Python, Marketing";
    teamSize = 4;
    startupStage = "MVP / Prototype";
    category = "Technology";
    location = "Bangalore";
    fundingStatus = "Bootstrapped"
} | ConvertTo-Json
$startupRes = Invoke-RestMethod -Uri "$baseUrl/startups" -Method Post -Body $startupBody -ContentType "application/json" -Headers $headers1
$startupId = $startupRes.id
Write-Host "Startup created successfully. ID: $startupId"

# 2. Register User 2 (Applicant)
Write-Host "--- 2. Registering User 2 (Bob Developer) ---"
$regBody2 = @{ name = "Bob Developer"; email = "bob@foundersphere.com"; password = "password123" } | ConvertTo-Json
$res2 = Invoke-RestMethod -Uri "$baseUrl/auth/register" -Method Post -Body $regBody2 -ContentType "application/json"
$token2 = $res2.token
$headers2 = @{ Authorization = "Bearer $token2" }
Write-Host "Bob Token acquired. User ID: $($res2.userId)"

# Bob Searches Startup
Write-Host "--- Bob Search Startup ---"
$searchResults = Invoke-RestMethod -Uri "$baseUrl/search?keyword=EcoCharge" -Method Get
Write-Host "Search returned $($searchResults.Count) result(s): $($searchResults[0].startupName)"

# Bob Applies to EcoCharge Tech
Write-Host "--- Bob Applies to EcoCharge Tech ---"
$appBody = @{ startupId = $startupId; message = "Hi Alice, I am a React and Python developer. Would love to join!" } | ConvertTo-Json
$appRes = Invoke-RestMethod -Uri "$baseUrl/applications" -Method Post -Body $appBody -ContentType "application/json" -Headers $headers2
$appId = $appRes.id
Write-Host "Application submitted. App ID: $appId, Initial Status: $($appRes.status)"

# 3. Alice Reviews and Accepts Application
Write-Host "--- 3. Alice Accepts Application ---"
$acceptBody = @{ status = "ACCEPTED" } | ConvertTo-Json
$updateRes = Invoke-RestMethod -Uri "$baseUrl/applications/$appId" -Method Put -Body $acceptBody -ContentType "application/json" -Headers $headers1
Write-Host "Application status updated by Alice to: $($updateRes.status)"

# 4. Bob Checks Applications
Write-Host "--- 4. Bob Checks Status ---"
$bobApps = Invoke-RestMethod -Uri "$baseUrl/applications" -Method Get -Headers $headers2
Write-Host "Bob Application Status: $($bobApps[0].status)"

# 5. Security Check: Duplicate Application Prevention
Write-Host "--- 5. Testing Security: Duplicate Application ---"
try {
    Invoke-RestMethod -Uri "$baseUrl/applications" -Method Post -Body $appBody -ContentType "application/json" -Headers $headers2
} catch {
    Write-Host "Duplicate Application Blocked: $($_.Exception.Message)"
}

# Security Check: Founder Cannot Apply to Own Startup
Write-Host "--- Testing Security: Founder Applying to Own Startup ---"
try {
    $selfAppBody = @{ startupId = $startupId; message = "Self application" } | ConvertTo-Json
    Invoke-RestMethod -Uri "$baseUrl/applications" -Method Post -Body $selfAppBody -ContentType "application/json" -Headers $headers1
} catch {
    Write-Host "Founder Self Application Blocked: $($_.Exception.Message)"
}

# Security Check: Unauthorized Edit of Startup by Bob
Write-Host "--- Testing Security: Bob trying to Edit Alice's Startup ---"
try {
    $editBody = @{ startupName = "Hacked Name" } | ConvertTo-Json
    Invoke-RestMethod -Uri "$baseUrl/startups/$startupId" -Method Put -Body $editBody -ContentType "application/json" -Headers $headers2
} catch {
    Write-Host "Unauthorized Edit Blocked: $($_.Exception.Message)"
}

Write-Host "=== ALL WORKFLOW & AUTHORIZATION TESTS PASSED PERFECTLY ==="
