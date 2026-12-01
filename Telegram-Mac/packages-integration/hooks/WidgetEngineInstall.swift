import Foundation
import WidgetEngineXPC

func installWidgetEngineService() {
    let serviceName = WidgetEngineXPC.embeddedServiceName() ?? "com.aleops.SwiftgramMac.WidgetEngineService"
    WidgetEngineXPC.install(serviceName: serviceName)
}
