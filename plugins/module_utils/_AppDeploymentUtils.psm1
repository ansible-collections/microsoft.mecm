# Copyright: (c) 2026, Ansible Project
# GNU General Public License v3.0+ (see COPYING or https://www.gnu.org/licenses/gpl-3.0.txt)

# NOTE: "return" in powershell does not work as many people expect. Read the PS docs before using it.

# Maps deploy_purpose names to the OfferTypeID values on SMS_ApplicationAssignment.
$DEPLOY_PURPOSE_MAP = @{
    'Required' = 0
    'Available' = 2
}

# Maps deploy_action names to the DesiredConfigType values on SMS_ApplicationAssignment.
$DEPLOY_ACTION_MAP = @{
    'Install' = 1
    'Uninstall' = 2
}


function Test-AppDeploymentIsAvailable {
    param (
        [Parameter(Mandatory = $true)][object]$deployment
    )
    return [int]$deployment.OfferTypeID -eq $DEPLOY_PURPOSE_MAP['Available']
}


function Format-AppDeploymentResult {
    param (
        [Parameter(Mandatory = $true)][object]$deployment
    )
    $purpose_int = [int]$deployment.OfferTypeID
    $action_int = [int]$deployment.DesiredConfigType
    $purpose_key = ($DEPLOY_PURPOSE_MAP.GetEnumerator() | Where-Object { $_.Value -eq $purpose_int } | Select-Object -First 1).Key
    $action_key = ($DEPLOY_ACTION_MAP.GetEnumerator() | Where-Object { $_.Value -eq $action_int } | Select-Object -First 1).Key

    return @{
        name = $deployment.ApplicationName
        collection_name = $deployment.CollectionName
        deploy_purpose = if ($purpose_key) { $purpose_key } else { $purpose_int.ToString() }
        deploy_action = if ($action_key) { $action_key } else { $action_int.ToString() }
        available_date_time = Format-DateTimeAsStringSafely -dateTimeObject $deployment.StartTime
        deadline_date_time = Format-DateTimeAsStringSafely -dateTimeObject $deployment.EnforcementDeadline
    }
}
