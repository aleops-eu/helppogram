import Cocoa
import TGUIKit
import SceneEffects

@available(macOS 10.15, *)
public final class ChatWalletUnavailableCardView: View, ChatWalletCardView {
    public var onDiamondLanding: ((CGFloat) -> Void)?
    public var onArrivalInterrupted: (() -> Void)?
    public var isDiamondExpanded: Bool {
        return false
    }

    public func update(amount: Int64, isIncoming: Bool, name: String, address: String) {
    }

    public func updateShimmer(visible: Bool, repeating: Bool, animated: Bool, completion: (() -> Void)?) {
        completion?()
    }

    public func updateTransferState(isSending: Bool, isPending: Bool, animateCompletion: Bool) {
    }

    public func resetTransferState() {
    }

    public func setAwaitingTransferFlight(_ awaiting: Bool, animated: Bool) {
    }

    public func transferDiamondTarget(in view: NSView) -> (center: NSPoint, width: CGFloat)? {
        return nil
    }

    public func acceptTransferDiamond(_ diamond: InteractiveDiamondView) {
        diamond.removeFromSuperview()
    }

    public func setCovered(_ covered: Bool) {
    }

    public func prepareIncomingTransferAnimation() {
    }

    public func updateIncomingTransferAnimation(startTime: CFTimeInterval, at timestamp: CFTimeInterval) -> Double {
        return 1.0
    }

    public func finishIncomingTransferAnimation() {
    }
}
