Do {
    $date = Get-Date -Format "yyyy-MM-dd"
    "System Status"
    #Showing CPU usage
    $cpuUsage = Get-Counter '\Processor(_Total)\% Processor Time'
    $cpuUsage = [math]::Round($cpuUsage.CounterSamples.CookedValue, 0)
    "Cpu Usage: $cpuUsage%"  #Writing to console.
    #Show Memory Usage
    $Memory = Get-CIMInstance Win32_OperatingSystem | Select FreePhysicalMemory, TotalVisibleMemorySize
    $usedMemory = ($Memory.TotalVisibleMemorySize - $Memory.FreePhysicalMemory) / $Memory.TotalVisibleMemorySize * 100
    $usedMemory = [math]::Round($usedMemory, 0)
    "Used memory: $usedMemory%" 

    $time = Get-Date -Format "hh:mm:ss"
    if ($usedMemory -gt 85){ #If memory usage is above 85%, will try to kill the process using the most amount of memory
        "$time - WARNING: Memory usage is over 85%!" >> C:\Users\991729186\Documents\Log_Files\Lab1_$date.txt
        try{
   
            $highMemProcess = Get-Process | Sort-Object -Property WS | Select-Object -Last 1
            $processid = $highMemProcess.Id
            $pname = $highMemProcess.ProcessName
            "$time - Killed Process $processid : $pname " >> C:\Users\991729186\Documents\Log_Files\Lab1_$date.txt
            "$time - Killed Process $processid : $pname" #Writing to console.
            Stop-Process -Id $highMemProcess.Id
        }

        catch{ #If it couldn't kill the process, it was most likely a system process that PS didn't have access to.
            "$time - Process $pid could not be killed, most likely a system process." >> C:\Users\991729186\Documents\Log_Files\Lab1_$date.txt
            "$time - Process $pid could not be killed, most likely a system process." #Writing to console.
        } 
    }

    #Show Drive Space
    $driveSpace = Get-PSDrive C | Select Used, Free
    $totalDriveSpace = $driveSpace.Used + $driveSpace.Free
    $usedDriveSpace = ($driveSpace.Used / $totalDriveSpace) * 100

    $usedDriveSpace = [math]::Round($usedDriveSpace, 0)
    "Used Drive Space: $usedDriveSpace%"
    $time = Get-Date -Format "hh:mm:ss"
    if ($usedDriveSpace -gt 85){ #If theres less than 15% drive space, will try to delete everything within the temp folder except for whats currently being used.
        "$time - CRITICAL: Less than 15% Disk space remaining!" >> C:\Users\991729186\Documents\Log_Files\Lab1_$date.txt
        "$time - CRITICAL: Less than 15% Disk space remaining!"
        try{
            Remove-Item -Path C:\Users\991729~1\AppData\Local\Temp\* -Force -Recurse -ErrorAction Stop
            "$time - Space Freed" >> C:\Users\991729186\Documents\Log_Files\Lab1_$date.txt
            "$time - Space Freed"
        }
        catch{
            #If a temp file is in use, will avoid deletion error and log this instead
            "$time - Space Freed, some files in use" >> C:\Users\991729186\Documents\Log_Files\Lab1_$date.txt
            "$time - Space Freed, some files in use" #Writing to console.
        }
   
    }

    "`nFailed Login Attempts"
    #Checks Event Viewer to see if any failed logins have occured. Logs if there have been some or if none have occured.
    $failedlogins = Get-WinEvent -FilterHashTable @{LogName="Security"; ID=4625} | Select-Object TimeCreated, Message
    try{
        $time = Get-Date -Format "hh:mm:ss"
        Write-Host "No failed logins at time $time"
        "No failed logins at time $time" >> C:\Users\991729186\Documents\Log_Files\Lab1_$date.txt

        foreach ($entry in $failedlogins){ # Splitting up the message so that it's not super long, grabbing the username of user who failed to login
           Write-Host $entry.TimeCreated " - " -NoNewLine
           $account = ($entry.Message -split '\n')[12]
           $username = ($account -split ":", 2)[1].Trim()
           
           Write-Host ($entry.Message -split '\n')[0] " Username:" $username #Write to console who failed to login
        }

        Write-EventLog -LogName "Lab1-Monitoring" -Source "Lab1-Monitoring" -EventId 4625 -Message "A failed login was attempted."
        $time = Get-Date -Format "hh:mm:ss"
        "$time - [SECURITY ALERT] Multiple failed login attempts detected for user: $username, identified by Eirik Yates, 991729186> on $date" #Writing to console.
        "$time - [SECURITY ALERT] Multiple failed login attempts detected for user: $username, identified by Eirik Yates, 991729186> on $date" >> C:\Users\991729186\Documents\Log_Files\Lab1_$date.txt
    }
    catch{
        $time = Get-Date -Format "hh:mm:ss"
        Write-Host "No failed logins at time $time"
        "No failed logins at time $time" >> C:\Users\991729186\Documents\Log_Files\Lab1_$date.txt
    }

    "Account Lockouts"
    try{
        $accountlockouts = Get-WinEvent -FilterHashTable @{LogName="Security"; ID=4740} -ErrorAction Stop| Select-Object TimeCreated, Message
         foreach ($entry in $accountlockouts){ # Splitting up the message so that it's not super long, grabbing the username of account that got locked.
         Write-Host $entry.TimeCreated " - " -NoNewLine
         $account = ($entry.Message -split '\n')[11]
         $username = ($account -split ":", 2)[1].Trim()
         Write-Host ($entry.Message -split '\n')[0] " Username:" $username
         }
         Write-EventLog -LogName "Lab1-Monitoring" -Source "Lab1-Monitoring" -EventId 4740 -Message "An account was locked out."
         $time = Get-Date -Format "hh:mm:ss"
        "$time - [SECURITY ALERT] Account Lockouts detected for user: $username, identified by Eirik Yates, 991729186> on $date"
        "$time - [SECURITY ALERT] Unexpected services stopped for user: $username, identified by Eirik Yates, 991729186 on $date" >>  C:\Users\991729186\Documents\Log_Files\Lab1_$date.txt
    }
    catch{
        $time = Get-Date -Format "hh:mm:ss"
        Write-Host "No account lockouts at time $time"
        "No account lockouts at time $time" >> C:\Users\991729186\Documents\Log_Files\Lab1_$date.txt
    }

   
   
    "Unexpected Service stops"
    try{
        Get-WinEvent -FilterHashTable @{LogName="System"; ID=7034} -ErrorAction Stop | Select-Object TimeCreated, Message
        Write-EventLog -LogName "Lab1-Monitoring" -Source "Lab1-Monitoring" -EventId 7034 -Message "A service was stopped unexpectedly."
        $time = Get-Date -Format "hh:mm:ss"
        "$time - [SECURITY ALERT] Unexpected services stopped, identified by Eirik Yates, 991729186 on $date"
    }
    catch{
        "$time - No Unexpected Service Stops.`n" >> C:\Users\991729186\Documents\Log_Files\Lab1_$date.txt
    }

    #Start-Sleep -Seconds 30 #Sleep for 30 seconds after initial reading to see if the CPU usage is still above 80, then log

    $cpuUsage = Get-Counter '\Processor(_Total)\% Processor Time'
    $cpuUsage = [math]::Round($cpuUsage.CounterSamples.CookedValue, 0)

    if ( $cpuUsage -gt 80){
        $time = Get-Date -Format "hh:mm:ss"
        $highCpuProcess = Get-Process | Sort-Object -Property CPU | Select-Object -Last 1
        $pname = $highCpuProcess.ProcessName
        $processid = $highCpuProcess.Id
        "$time - CPU usage more than %80 for 30 seconds! Logging process $pname for future inspection."
        "$time - CPU usage more than %80 for 30 seconds! Logging process $pname for future inspection." >> C:\Users\991729186\Documents\Log_Files\Lab1_$date.txt
   
    }

    Start-Sleep -Seconds 31 #Sleep for another 31 seconds to make it over a minute. If still at %80, kill the top process.

    if ( $cpuUsage -gt 80){
        $time = Get-Date -Format "hh:mm:ss"
        $highCpuProcess = Get-Process | Sort-Object -Property CPU | Select-Object -Last 1 #Get highest running process
        #Seperating the variables since it doesn't print out to the file properly otherwise
        $pname = $highCpuProcess.ProcessName
        $processid = $highCpuProcess.Id
        "$time - CPU Usage is higher than %80! Killing process $processid : $pname" >> C:\Users\991729186\Documents\Log_Files\Lab1_$date.txt
        "$time - CPU Usage is higher than %80! Killing process $processid : $pname"
        Stop-Process -Id $highCpuProcess.Id #Kills top running process
    }

}
while ($true)
