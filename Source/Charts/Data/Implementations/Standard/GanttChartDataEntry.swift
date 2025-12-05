//
//  GanttChartDataEntry.swift
//  Charts
//
//  Created by Greg Ladewig on 1/21/20.
//

import Foundation


open class GanttChartDataEntry : ChartDataEntry
{
    /// the x value
    @objc open var x1 = 0.0
    @objc open var x2 = 0.0
    @objc open var width = 0.0
    
    public required init()
    {
        super.init()
    }
    
    /// An Entry represents one single entry in the chart.
    ///
    /// - Parameters:
    ///   - x: the x value
    ///   - y: the y value (the actual value of the entry)
    @objc public init(x1: Double, x2: Double, y: Double)
    {
        self.x1 = x1
        self.x2 = x2
        self.width = x2 - x1
        super.init(x: (x2+x1)/2.0, y: y)
    }
    
    /// An Entry represents one single entry in the chart.
    ///
    /// - Parameters:
    ///   - x: the x value
    ///   - y: the y value (the actual value of the entry)
    ///   - data: Space for additional data this Entry represents.
    
    @objc public convenience init(x1: Double, x2: Double, y: Double, data: Any?)
    {
        self.init(x1: x1, x2: x2, y: y)
        self.data = data
    }
    
    /// An Entry represents one single entry in the chart.
    ///
    /// - Parameters:
    ///   - x: the x value
    ///   - y: the y value (the actual value of the entry)
    ///   - icon: icon image
    
    @objc public convenience init(x1: Double, x2: Double, y: Double, icon: NSUIImage?)
    {
        self.init(x1: x1, x2: x2, y: y)
        self.icon = icon
    }
    
    /// An Entry represents one single entry in the chart.
    ///
    /// - Parameters:
    ///   - x: the x value
    ///   - y: the y value (the actual value of the entry)
    ///   - icon: icon image
    ///   - data: Space for additional data this Entry represents.
    
    @objc public convenience init(x1: Double, x2: Double, y: Double, icon: NSUIImage?, data: Any?)
    {
        self.init(x1: x1, x2: x2, y: y)
        self.icon = icon
        self.data = data
    }
        
    // MARK: NSObject
    
    open override var description: String
    {
        return "GanttChartDataEntry, x1: \(x1), x2: \(x2), y \(y)"
    }
    
    // MARK: NSCopying
    
    open override func copy(with zone: NSZone? = nil) -> Any
    {
        let copy = type(of: self).init()
        
        copy.x1 = x1
        copy.x2 = x2
        copy.width = width
        copy.x = x
        copy.y = y
        
        return copy
    }
}

// MARK: Equatable
extension GanttChartDataEntry/*: Equatable*/ {
    open override func isEqual(_ object: Any?) -> Bool {
        guard let object = object as? GanttChartDataEntry else { return false }

        if self === object
        {
            return true
        }

        return y == object.y
            && x == object.x
            && width == object.width
    }
}
