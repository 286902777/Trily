//
//  TEmptyView.swift
//  Trily
//
//  Created by myfy on 2026/7/10.
//

import SnapKit
import UIKit

final class TEmptyView: UIView {
    private var imageCenterYConstraint: Constraint?
    private let artworkView = UIImageView(image: UIImage(named: "trily_empty_state_artwork"))
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        buildViewHierarchy()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        buildViewHierarchy()
    }

    func setImageCenterYOffset(_ offset: CGFloat) {
        imageCenterYConstraint?.update(offset: offset)
    }

    private func buildViewHierarchy() {
        isUserInteractionEnabled = false
        artworkView.contentMode = .scaleAspectFit
        addSubview(artworkView)
        artworkView.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            imageCenterYConstraint = make.centerY.equalToSuperview().offset(-40).constraint
        }
    }
}
