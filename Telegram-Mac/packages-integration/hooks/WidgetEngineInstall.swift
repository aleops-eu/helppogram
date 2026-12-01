import Foundation
import WidgetEngineXPC

func installWidgetEngineService() {
    let serviceName = WidgetEngineXPC.embeddedServiceName() ?? "com.aleops.Helppogram.WidgetEngineService"
    WidgetEngineXPC.install(serviceName: serviceName)
}
