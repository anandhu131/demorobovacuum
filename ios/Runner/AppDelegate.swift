import Foundation
import Flutter
import UIKit
import CoreBluetooth
import ThingSmartBaseKit
import ThingSmartBLEKit
import ThingSmartDeviceKit
//import GRConfigSocket
import SystemConfiguration.CaptiveNetwork
import Photos
import ThingCameraUIKit
import ThingSmartMiniAppBizBundle
import ThingSmartBizCore
import ThingSmartDeviceCoreKit
import ThingModuleManager

@UIApplicationMain
@objc class AppDelegate: FlutterAppDelegate {
  
  // Properties for ThingSmart SDK
  var homeManagerInstance: ThingSmartHomeManager?
  var homeInstance: ThingSmartHome?
  var deviceInstance: ThingSmartDevice?
  var devId: String?
  
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    
    let controller : FlutterViewController = window?.rootViewController as! FlutterViewController
    let nativeChannel = FlutterMethodChannel(name: "com.example.demorobovacuum/native",
                                           binaryMessenger: controller.binaryMessenger)
      
      ThingSmartSDK.sharedInstance().start(withAppKey: "c39uk57erxxjw94ffqkj", secretKey: "hcekynpmmd4cadt7s97cknac7vtc4m3u")
      ThingMiniAppClient.initialClient().initialize()
    
    nativeChannel.setMethodCallHandler({
      (call: FlutterMethodCall, result: @escaping FlutterResult) -> Void in
      
      switch call.method {
      case "getNativeMessage":
        self.getNativeMessage(result: result)
      case "openMiniApp":
        self.openMiniApp(homeId: 72220163, devId: "bfe5a0042ffcae907bghlx", deviceName: "3", languageCode: "en")
        result("Mini app opened successfully")
      default:
        result(FlutterMethodNotImplemented)
      }
    })
      
    let miniBool = ThingModuleManager.sharedInstance().application(application, didFinishLaunchingWithOptions: launchOptions)
    let superBool = super.application(application, didFinishLaunchingWithOptions: launchOptions)
    
    GeneratedPluginRegistrant.register(with: self)
    return miniBool || superBool
  }
  
  private func getNativeMessage(result: @escaping FlutterResult) {
    let message = "Hello from iOS Native Swift! Current time: \(Date())"
    result(message)
  }
  
  func openMiniApp(homeId: CLongLong, devId: String, deviceName: String, languageCode: String){
    self.homeManagerInstance = ThingSmartHomeManager()
    self.homeManagerInstance?.getHomeList {
        (homes) in
        self.homeInstance = ThingSmartHome(homeId: homeId)
        self.homeInstance?.getDataWithSuccess { data in
            if data != nil{
                self.deviceInstance = ThingSmartDevice(deviceId: devId)
                self.devId = devId
                ThingMiniAppClient.initialClient().initialize()
                
                // Add more parameters to the dictionary
                let dic: [String: Any] = [
                    "deviceId": devId,
                    "robotVacuumName": deviceName,
                    "languageCode": languageCode,
                ]
                
                ThingMiniAppClient.coreClient().clearCache()
                
                let impl = ThingSmartBizCore.sharedInstance().service(of: ThingPanelProtocol.self) as? ThingPanelProtocol
                impl?.gotoPanelViewController(withDevice: self.deviceInstance?.deviceModel, group: nil, initialProps: dic, contextProps: nil, completion: { (error: Error?) in
                })
                
            }
        } failure: { error in
            print("Error \(String(describing: error))")
        }
    } failure: { (error) in
        print("Error \(String(describing: error))")
    }
  }
}
