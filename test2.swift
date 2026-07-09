import UIKit

class MyCell: UITableViewCell {
    override func layoutSubviews() {
        super.layoutSubviews()
        if self.selectionStyle != .none {
            print("Changing selection style")
            self.selectionStyle = .none
        }
    }
}

let cell = MyCell()
cell.layoutSubviews()
print("Selection style is: \(cell.selectionStyle.rawValue)")
