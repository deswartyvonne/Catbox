//
//  UsageViewController.swift
//  ScoutHawk
//
//  Created by apple on 3/31/25.
//

import Cocoa
import EventKit

class UsageViewController: NSViewController {
    
    @IBOutlet weak var cpuLabel: NSTextField!
    @IBOutlet weak var ramLabel: NSTextField!
    var updateTimer: Timer?
    var monitor: SystemM?
    @IBOutlet var logTextView: NSTextView!
    @IBOutlet var eventsTextView: NSTextView!
    @IBOutlet var SecToolsTextView: NSTextView!
    
    @IBOutlet weak var pathFileTextField: NSTextField!
    {
        didSet {
            if pathFileTextField != nil {
                pathFileTextField.isEditable = true
                pathFileTextField.isSelectable = true
                pathFileTextField.allowsEditingTextAttributes = true
            } else {
                        print("⚠️ Warning: pathTextField is nil")
            }
        }
    }
    
    @IBOutlet weak var pathTextField: NSTextField!
    {
        didSet {
            if pathTextField != nil {
                pathTextField.isEditable = true
                pathTextField.isSelectable = true
                pathTextField.allowsEditingTextAttributes = true
            } else {
                        print("⚠️ Warning: pathTextField is nil")
            }
        }
    }
    
    
    static func freshController() -> UsageViewController {
        let storyboard = NSStoryboard(name: "Main", bundle: nil)
        guard let viewController = storyboard.instantiateController(withIdentifier: "UsageViewController") as? UsageViewController else {
            fatalError("Could not load UsageViewController from Main.storyboard")
        }
        return viewController
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        startUpdatingUsage()
    }

    func startUpdatingUsage() {
        updateTimer = Timer.scheduledTimer(timeInterval: 2.0, target: self, selector: #selector(updateUsagePeriodically), userInfo: nil, repeats: true)
    }
    
    @IBAction func browseFolder(_ sender: Any) {
        let dialog = NSOpenPanel()
            dialog.title = "Select Folder"
            dialog.canChooseDirectories = true
            dialog.canChooseFiles = false
            dialog.allowsMultipleSelection = false
            dialog.showsHiddenFiles = true

            if dialog.runModal() == .OK, let url = dialog.url {
                pathTextField.stringValue = url.path
                logMessage("📂 Selected folder: \(url.path)")
            }
    }
    
    @IBAction func browseFile(_ sender: Any) {
        let dialog = NSOpenPanel()
            dialog.title = "Select File"
            dialog.canChooseDirectories = true
            dialog.canChooseFiles = true
            dialog.allowsMultipleSelection = false
            dialog.showsHiddenFiles = true

            if dialog.runModal() == .OK, let url = dialog.url {
                pathFileTextField.stringValue = url.path
                logMessage("📂 Selected file: \(url.path)")
            }
    }
    
    @IBAction func btnQuit(_ sender: Any) {
        NSApp.terminate(nil)
    }
    
    @IBAction func startMonitoring(_ sender: Any) {
        let folderPath = pathTextField.stringValue.trimmingCharacters(in: .whitespacesAndNewlines)
                guard !folderPath.isEmpty else {
                    logMessage("⚠️ Invalid folder path entered.")
                    return
                }
        
        let filePath = pathFileTextField.stringValue.trimmingCharacters(in: .whitespacesAndNewlines)
                guard !filePath.isEmpty else {
                    logMessage("⚠️ Invalid file path entered.")
                    return
                }
        
                monitor = SystemM()
                monitor?.setLogHandler { [weak self] message in
                    self?.logMessage(message)
                }
        
                monitor?.startMonitoring(folderPath: folderPath)
                monitor?.monitorPermissions(folderPath: folderPath)
                monitor?.monitorFileAccess(filePath: filePath)
    }
    
    @IBAction func stopMonitoring(_ sender: Any) {
        monitor?.stopAllMonitoring()
        logMessage("🛑 All monitoring stopped by user.")
    }
    
    func SecCheck(){
        
        let fileMan = FileManager.default
        var isDir = ObjCBool(true)
        var ResultList = [String]()
        
        do {
            let myWorkspace = NSWorkspace.shared
            let processes = myWorkspace.runningApplications
            var procList = [String]()
            for i in processes {
                let str1 = "\(i)"
                procList.append(str1)
            }
            let processes2 = procList.joined(separator: ", ")
            
           
            var b = 0
            
            if processes2.contains("CbOsxSensorService") || fileMan.fileExists(atPath: "/Applications/CarbonBlack/CbOsxSensorService"){
                ResultList.append("[+] Carbon Black OSX Sensor installed.")
                b = 1
            }
            if processes2.contains("CbDefense") || fileMan.fileExists(atPath: "/Applications/Confer.app",isDirectory: &isDir){
                ResultList.append("[+] Carbon Black Defense A/V installed")
                b = 1
            }
            if processes2.contains("ESET") || processes2.contains("eset") || fileMan.fileExists(atPath: "Library/Application Support/com.eset.remoteadministrator.agent",isDirectory: &isDir){
                ResultList.append("[+] ESET A/V installed")
                b = 1
            }
            if processes2.contains("Littlesnitch") || processes2.contains("Snitch") || fileMan.fileExists(atPath: "/Library/Little Snitch/", isDirectory: &isDir) {
                ResultList.append("[+] Little snitch firewall found")
                b = 1
            }
            if processes2.contains("xagt") || fileMan.fileExists(atPath: "/Library/FireEye/xagt",isDirectory: &isDir) {
                ResultList.append("[+] FireEye HX agent installed")
                b = 1
            }
            if processes2.contains("falcond") || fileMan.fileExists(atPath: "/Library/CS/falcond") || fileMan.fileExists(atPath: "/Applications/Falcon.app/Contents/Resources",isDirectory: &isDir) {
                ResultList.append("[+] Crowdstrike Falcon agent found")
                b = 1
            }
            if processes2.contains("OpenDNS") || processes2.contains("opendns") || fileMan.fileExists(atPath: "/Library/Application Support/OpenDNS Roaming Client/dns-updater") {
                ResultList.append("[+] OpenDNS Client running")
                b = 1
            }
            if processes2.contains("SentinelOne") || processes2.contains("sentinelone"){
                ResultList.append("[+] SentinelOne agent running")
                b = 1
            }
            if processes2.contains("GlobalProtect") || processes2.contains("/PanGPS") || fileMan.fileExists(atPath: "/Library/Logs/PaloAltoNetworks/GlobalProtect",isDirectory: &isDir) || fileMan.fileExists(atPath: "/Library/PaloAltoNetworks",isDirectory: &isDir){
                ResultList.append("[+] Global Protect PAN VPN client running")
                b = 1
            }
            if processes2.contains("HostChecker") || processes2.contains("pulsesecure") || fileMan.fileExists(atPath: "/Applications/Pulse Secure.app",isDirectory: &isDir) || processes2.contains("Pulse-Secure"){
                ResultList.append("[+] Pulse VPN client running")
                b = 1
            }
            if processes2.contains("AMP-for-Endpoints") || fileMan.fileExists(atPath: "/opt/cisco/amp",isDirectory: &isDir){
                ResultList.append("[+] Cisco AMP for endpoints found")
                b = 1
            }
            if fileMan.fileExists(atPath: "/usr/local/bin/jamf") || fileMan.fileExists(atPath: "/usr/local/jamf"){
                ResultList.append("[+] JAMF found on this host")
                b = 1
            }
            if fileMan.fileExists(atPath: "/Library/Application Support/Malwarebytes",isDirectory: &isDir){
                ResultList.append("[+] Malwarebytes A/V found on this host")
                b = 1
            }
            if fileMan.fileExists(atPath: "/usr/local/bin/osqueryi"){
                ResultList.append("[+] osqueryi found")
                b = 1
            }
            if fileMan.fileExists(atPath: "/Library/Sophos Anti-Virus/",isDirectory: &isDir){
                ResultList.append("[+] Sophos antivirus found")
                b = 1
            }
            if processes2.contains("lulu") || fileMan.fileExists(atPath: "/Library/Objective-See/Lulu",isDirectory: &isDir) || fileMan.fileExists(atPath: "/Applications/LuLu.app",isDirectory: &isDir) {
                ResultList.append("[+] Objective-See LuLu firewall found")
                b = 1
            }
            if processes2.contains("dnd") || fileMan.fileExists(atPath: "/Library/Objective-See/DND",isDirectory: &isDir) || fileMan.fileExists(atPath: "/Applications/Do Not Disturb.app/",isDirectory: &isDir) {
                ResultList.append("[+] Objective-See Do Not Disturb, physical access detection tool, found")
                b = 1
            }
            if processes2.contains("WhatsYourSign") || fileMan.fileExists(atPath: "/Applications/WhatsYourSign.app",isDirectory: &isDir) {
                ResultList.append("[+] Objective-See Whats Your Sign, code signature information tool, found")
                b = 1
            }
            // Knock Knock
            if processes2.contains("KnockKnock") || fileMan.fileExists(atPath: "/Applications/KnockKnock.app",isDirectory: &isDir) {
                ResultList.append("[+] Objective-See Knock Knock, persistent software detection tool, found")
                b = 1
            }
            if processes2.contains("reikey") || fileMan.fileExists(atPath: "/Applications/ReiKey.app",isDirectory: &isDir) {
                ResultList.append("[+] Objective-See ReiKey, keyboard event taps detection tool, found")
                b = 1
            }
            if processes2.contains("OverSight") || fileMan.fileExists(atPath: "/Applications/OverSight.app",isDirectory: &isDir) {
                ResultList.append("[+] Objective-See Over Sight, microphone and camera monitor tool, found")
                b = 1
            }
            if processes2.contains("KextViewr") || fileMan.fileExists(atPath: "/Applications/KextViewr.app",isDirectory: &isDir) {
                ResultList.append("[+] Objective-See KextViewr, kernel module detection tool, found")
                b = 1
            }
            if processes2.contains("blockblock") || fileMan.fileExists(atPath: "/Applications/BlockBlock Helper.app",isDirectory: &isDir) {
                ResultList.append("[+] Objective-See Block Block, persistent location monitoring tool, found")
                b = 1
            }
            if processes2.contains("Netiquette") || fileMan.fileExists(atPath: "/Applications/Netiquette.app",isDirectory: &isDir) {
                ResultList.append("[+] Objective-See Netiquette, network monitoring tool, found")
                b = 1
            }
            if processes2.contains("processmonitor") || fileMan.fileExists(atPath: "/Applications/ProcessMonitor.app",isDirectory: &isDir) {
                ResultList.append("[+] Objective-See ProcessMonitor, process monitoring tool, found")
                b = 1
            }
            if processes2.contains("filemonitor") || fileMan.fileExists(atPath: "/Applications/FileMonitor.app",isDirectory: &isDir) {
                ResultList.append("[+] Objective-See FileMonitor, file monitoring tool, found")
                b = 1
            }
            
            if b == 0{
                ResultList.append("[-] No security products found.")
            }
            
        } catch {
            ResultList.append("[-] Error listing running applications")
        }
        
        self.SecToolsTextView.string = ResultList.joined(separator: "\n")
    }
    
    @objc func updateUsagePeriodically() {
        let cpuUsage = SystemM.getCPUUsage()
        let ramUsage = SystemM.getMemoryUsage()
        updateUsage(cpu: cpuUsage, ram: ramUsage)
        updateEventInfo()
        SecCheck()
    }
    
    func updateUsage(cpu: Double, ram: Double) {
        cpuLabel.stringValue = String(format: "CPU: %.1f%%", cpu)
        ramLabel.stringValue = String(format: "RAM: %.1f%%", ram)
    }

    func display(events: [EKEvent]) {
            DispatchQueue.main.async {
                if events.isEmpty {
                    self.eventsTextView.string = "There are no events today."
                    return
                }
                
                let formatter = DateFormatter()
                formatter.dateStyle = .none
                formatter.timeStyle = .short
                
                let lines = events.map { event -> String in
                    let start = formatter.string(from: event.startDate)
                    let end   = formatter.string(from: event.endDate)
                    let location = event.location ?? ""
                    
                    if location.isEmpty {
                        return "\(start)–\(end): \(event.title ?? "(No title)")"
                    } else {
                        return "\(start)–\(end): \(event.title ?? "(No title)") @ \(location)"
                    }
                }
                
                self.eventsTextView.string = lines.joined(separator: "\n")
            }
    }
    
    func updateEventInfo() {
        let store = EKEventStore()
        store.requestAccess(to: .event) { granted, error in
            if granted {
                let calendar = Calendar.current
                let startOfDay = calendar.startOfDay(for: Date())
                let endOfDay = calendar.date(byAdding: .day, value: 1, to: startOfDay)!

                let predicate = store.predicateForEvents(withStart: startOfDay,
                                                         end: endOfDay,
                                                         calendars: nil)
                let events = store.events(matching: predicate)
                self.display(events: events)
            }
        }
    }
    
    func logMessage(_ message: String) {
        DispatchQueue.main.async {
            let logText = "\(self.logTextView.string)\n\(message)"
            self.logTextView.string = logText
            self.logTextView.scrollToEndOfDocument(nil)
        }
    }
}

