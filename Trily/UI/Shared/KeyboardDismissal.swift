import UIKit

extension UITextField {
    func enableKeyboardDismissal(returnKeyType: UIReturnKeyType = .done) {
        self.returnKeyType = returnKeyType
        addTarget(self, action: #selector(trilyDismissKeyboard), for: .editingDidEndOnExit)
    }

    @objc private func trilyDismissKeyboard() {
        resignFirstResponder()
    }
}

extension UITextView {
    func addKeyboardDoneButton() {
        let toolbar = UIToolbar()
        toolbar.sizeToFit()
        toolbar.items = [
            UIBarButtonItem(barButtonSystemItem: .flexibleSpace, target: nil, action: nil),
            UIBarButtonItem(title: "Done", style: .done, target: self, action: #selector(trilyDismissKeyboard))
        ]
        inputAccessoryView = toolbar
    }

    @objc private func trilyDismissKeyboard() {
        resignFirstResponder()
    }
}
