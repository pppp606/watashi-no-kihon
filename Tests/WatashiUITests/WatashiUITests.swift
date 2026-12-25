import SwiftUI
import Testing
@testable import WatashiUI

@Suite struct WatashiUITests {
    /// 数字と単位を分ける（小数点・符号は数字の側）
    @Test func unitTextSplitsNumbersAndUnits() {
        let a = WUnitText.attributed("2時間30分", number: .title, unit: .caption)
        #expect(a.runs.count == 4)
        let b = WUnitText.attributed("不明", number: .title, unit: .caption)
        #expect(b.runs.count == 1)
        let c = WUnitText.attributed("−12.3km", number: .title, unit: .caption)
        #expect(c.runs.count == 2)
    }
}
