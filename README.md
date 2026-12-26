# Hospital Active Directory & Security Policy Lab

A hands-on Windows Server Active Directory lab modeling identity management, Role-Based Access Control (RBAC), automated PowerShell user onboarding, and healthcare security Group Policies (GPOs) for a hospital environment.

## Overview

In healthcare IT environments, protecting patient privacy and maintaining least-privilege access across clinical, administrative, IT, and contractor roles is essential. This lab builds a standalone hospital domain (`hospital.local`) on Windows Server 2019 in VMware Workstation and enforces core security baselines aligned with healthcare compliance practices (such as PHIPA/HIPAA).

I dug deeper into PowerShell automation for this lab—especially bulk CSV user onboarding—and really enjoyed seeing how much time it saves compared to manual account creation.

## Lab Environment

| Component | Details |
| --- | --- |
| Hypervisor | VMware Workstation |
| Operating System | Windows Server 2019 Standard (Desktop Experience) |
| Server Hostname | `HOSPITAL-DC01` |
| Active Directory Domain | `hospital.local` (NetBIOS: `HOSPITAL`) |
| Server Roles | Active Directory Domain Services (AD DS), DNS Server |

## Organizational Unit (OU) Hierarchy

```text
hospital.local
├── Hospital_Users
│   ├── Clinical_Staff
│   ├── Admin_Staff
│   ├── IT_Support
│   └── Contractors
├── Hospital_Workstations
└── Security_Groups
    ├── GG_Clinical_EHR
    ├── GG_Admin_Scheduling
    ├── GG_IT_Helpdesk
    └── GG_Contractors_Limited
```

## Role-Based Access Control (RBAC)

Instead of assigning permissions per user, department accounts are mapped to Global Security Groups:

| Security Group | Target Department OU | Purpose |
| --- | --- | --- |
| `GG_Clinical_EHR` | `Clinical_Staff` | Clinical staff access to Electronic Health Record (EHR) systems |
| `GG_Admin_Scheduling` | `Admin_Staff` | Administrative access to patient scheduling and front-desk tools |
| `GG_IT_Helpdesk` | `IT_Support` | Tier 1/2 IT support and administration tools |
| `GG_Contractors_Limited` | `Contractors` | Restricted, least-privilege contractor access |

## Automated Bulk User Onboarding (PowerShell + CSV)

To model realistic HR-to-IT onboarding, [`Import-HospitalUsers.ps1`](Import-HospitalUsers.ps1) reads sample staff records from [`new_hires.csv`](new_hires.csv) and for each employee:

1. Creates the Active Directory account inside the correct department OU under `OU=Hospital_Users,DC=hospital,DC=local`
2. Sets the user principal name (`username@hospital.local`) and temporary initial password
3. Enforces **Change Password at Next Logon** (`-ChangePasswordAtLogon $true`)
4. Assigns the user to their department's RBAC security group

### Running the Script

```powershell
Set-ExecutionPolicy RemoteSigned -Scope Process -Force
C:\HospitalADLab\Import-HospitalUsers.ps1
```

## Healthcare Security Group Policies (GPOs)

| GPO Name | Linked Scope | Security Controls Enforced |
| --- | --- | --- |
| **Default Domain Policy** | `hospital.local` (Domain-wide) | Minimum password length: `12` characters; maximum password age: `90` days; account lockout after `5` invalid logon attempts (30-minute lockout duration & reset counter) |
| **`GPO-Hospital-ScreenLock`** | `Hospital_Users` | Password-protected screen saver enabled with a `300`-second (5-minute) idle timeout to protect unattended clinical terminals |
| **`GPO-Hospital-BlockUSB`** | `Hospital_Workstations` | Removable Disks: Deny read, write, and execute access to reduce data loss and malware risk on clinical endpoints |

## Project Structure

```text
hospital-active-directory-lab/
├── Import-HospitalUsers.ps1       # PowerShell bulk AD user onboarding script
├── new_hires.csv                  # Sample hospital staff onboarding data
├── screenshots/                   # Verification screenshots
│   ├── aduc-ou-structure.png
│   ├── new-hires-csv.png
│   ├── powershell-script.png
│   ├── powershell-user-import.png
│   ├── rcac-group-membership.png
│   ├── gpo-password-policy.png
│   ├── gpo-account-lockout.png
│   ├── gpo-screenlock.png
│   └── gpo-block-usb.png
└── README.md
```

## Screenshots

Screenshots are stored separately in the [`screenshots/`](screenshots/) folder:

- [Active Directory OU structure & RBAC security groups](screenshots/aduc-ou-structure.png)
- [Sample HR onboarding CSV (`new_hires.csv`)](screenshots/new-hires-csv.png)
- [PowerShell onboarding script (`Import-HospitalUsers.ps1`)](screenshots/powershell-script.png)
- [PowerShell bulk user onboarding output](screenshots/powershell-user-import.png)
- [RBAC security group membership verification](screenshots/rcac-group-membership.png)
- [GPO: Strong password policy (12 characters, 90-day max age)](screenshots/gpo-password-policy.png)
- [GPO: Account lockout policy (5 invalid attempts)](screenshots/gpo-account-lockout.png)
- [GPO: Idle password-protected screen lock (`GPO-Hospital-ScreenLock`)](screenshots/gpo-screenlock.png)
- [GPO: Block removable USB storage (`GPO-Hospital-BlockUSB`)](screenshots/gpo-block-usb.png)

---

Built as a hands-on healthcare IT infrastructure portfolio lab.
