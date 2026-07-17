//
//  TEmptyView.swift
//  Trily
//
//  Created by myfy on 2026/7/10.
//

import UIKit
import SnapKit

class TEmptyView: UIView {
    private var imageCenterYConstraint: Constraint?

    private lazy var imageView: UIImageView = {
        let view = UIImageView()
        view.contentMode = .scaleAspectFit
        view.image = UIImage(named: "artboard_07")
        return view
    }()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setUI()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setUI()
    }

    private func setUI() {
        addSubview(imageView)
        imageView.snp.makeConstraints { (make) in
            make.centerX.equalToSuperview()
            imageCenterYConstraint = make.centerY.equalToSuperview().offset(-40).constraint
        }
    }

    func setImageCenterYOffset(_ offset: CGFloat) {
        imageCenterYConstraint?.update(offset: offset)
    }
}
