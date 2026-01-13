//
//  AppDelegate.swift
//  Catbox
//
//  Created by apple on 1/8/26.
//

import Cocoa


class AppDelegate: NSObject, NSApplicationDelegate {
    
    var statusItem: NSStatusItem!
    var popover: NSPopover!
    var CheckVersionInfo: String = ""
    
    
    func applicationDidFinishLaunching(_ aNotification: Notification) {
        setupStatusItem()
        setupPopover()
    }
    
    func applicationWillTerminate(_ aNotification: Notification) {
        // Insert code here to tear down your application
    }
    
    func applicationSupportsSecureRestorableState(_ app: NSApplication) -> Bool {
        return true
    }
    
    func setupStatusItem() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        if let button = statusItem.button {
            button.image = NSImage(systemSymbolName: "cpu", accessibilityDescription: nil)
            button.action = #selector(togglePopover(_:))
            button.target = self
        }
    }
    
    func setupPopover() {
        popover = NSPopover()
        popover.contentViewController = UsageViewController.freshController()
        popover.behavior = .semitransient
    }
    
    @objc func togglePopover(_ sender: AnyObject?) {
        if let button = statusItem.button {
            if popover.isShown {
                popover.performClose(nil)
            } else {
                popover.show(relativeTo: button.bounds, of: button, preferredEdge: .maxY)
                //updateUsage()
            }
        }
    }
    
}
