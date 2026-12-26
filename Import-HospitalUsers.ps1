Import-Module ActiveDirectory

$users = Import-Csv "C:\HospitalADLab\new_hires.csv"
$password = ConvertTo-SecureString "Welcome2026!" -AsPlainText -Force

foreach ($u in $users) {
    $ouPath = "OU=$($u.DepartmentOU),OU=Hospital_Users,DC=hospital,DC=local"

    New-ADUser `
        -Name "$($u.FirstName) $($u.LastName)" `
        -GivenName $u.FirstName `
        -Surname $u.LastName `
        -SamAccountName $u.Username `
        -UserPrincipalName "$($u.Username)@hospital.local" `
        -Path $ouPath `
        -AccountPassword $password `
        -Enabled $true `
        -ChangePasswordAtLogon $true

    Add-ADGroupMember -Identity $u.Group -Members $u.Username
    Write-Host "Created $($u.Username) in $($u.DepartmentOU) -> $($u.Group)" -ForegroundColor Green
}
