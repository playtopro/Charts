//
//  GanttChartRenderer.swift
//  Charts
//
//  Copyright 2015 Daniel Cohen Gindi & Philipp Jahoda
//  A port of MPAndroidChart for iOS
//  Licensed under Apache License 2.0
//
//  https://github.com/danielgindi/Charts
//

import Foundation
import CoreGraphics

open class GanttChartRenderer: LineScatterCandleRadarRenderer
{

    private lazy var accessibilityOrderedElements: [[NSUIAccessibilityElement]] = accessibilityCreateEmptyOrderedElements()

    @objc open weak var dataProvider: GanttChartDataProvider?
    
    @objc public init(dataProvider: GanttChartDataProvider, animator: Animator, viewPortHandler: ViewPortHandler)
    {
        super.init(animator: animator, viewPortHandler: viewPortHandler)
        
        self.dataProvider = dataProvider
    }
    
    open override func drawData(context: CGContext)
    {
        guard let lineData = dataProvider?.ganttData else { return }
        
        for i in 0 ..< lineData.dataSetCount
        {
            ///guard let set = lineData.getDataSetByIndex(i) else { continue }
            guard let set = lineData.dataSet(at: i) else { continue }
            
            if set.isVisible
            {
                if !(set is GanttChartDataSet)
                {
                    fatalError("Datasets for GanttChartRenderer must conform to GanttChartDataSet")
                }
                
                drawDataSet(context: context, dataSet: set as! GanttChartDataSet)
            }
        }
    }
    
    @objc open func drawDataSet(context: CGContext, dataSet: GanttChartDataSet)
    {
        if dataSet.count < 1
        {
            return
        }
        
        context.saveGState()
        
        drawLinear(context: context, dataSet: dataSet)
        
        context.restoreGState()
    }
    
    
    private var _barShadowRectBuffer: CGRect = CGRect()
    
    
    @objc open func drawLinear(context: CGContext, dataSet: GanttChartDataSet)
    {
        guard let dataProvider = dataProvider else { return }
        
        let trans = dataProvider.getTransformer(forAxis: dataSet.axisDependency)


        _xBounds.set(chart: dataProvider, dataSet: dataSet, animator: animator)
        
        context.saveGState()

        let range = (0...dataSet.count)
        for j in range
        {
            if let e = dataSet.entryForIndex(j) as? GanttChartDataEntry
            {
                _barShadowRectBuffer.origin.x = CGFloat(e.x1)
                _barShadowRectBuffer.size.width = CGFloat(e.width * animator.phaseX)

                _barShadowRectBuffer.origin.y = CGFloat(e.y - dataSet.barHeight/2.0)
                _barShadowRectBuffer.size.height = CGFloat(dataSet.barHeight * animator.phaseY)
                
                trans.rectValueToPixel(&_barShadowRectBuffer)
                
                if !viewPortHandler.isInBoundsLeft(_barShadowRectBuffer.origin.x + _barShadowRectBuffer.size.width)
                {
                    continue
                }
                
                if !viewPortHandler.isInBoundsRight(_barShadowRectBuffer.origin.x)
                {
                    break
                }
                
                context.setFillColor(dataSet.color(atIndex: j).cgColor)
                context.fill(_barShadowRectBuffer)
            }
        }
        
        context.restoreGState()
    }
    
    
    open override func drawValues(context: CGContext)
    {
        return;
    }

    open override func drawExtras(context: CGContext)
    {
        //drawCircles(context: context)
    }
    
    
    open override func drawHighlighted(context: CGContext, indices: [Highlight])
    {
        guard
            let dataProvider = dataProvider,
            let lineData = dataProvider.ganttData
            else { return }
        
        let chartXMax = dataProvider.chartXMax
        
        context.saveGState()
        
        for high in indices
        {
            guard let set = lineData.dataSet(at: high.dataSetIndex) as? GanttChartDataSet
                , set.isHighlightEnabled
                else { continue }
            
            guard let e = set.entryForXValue(high.x, closestToY: high.y) as? GanttChartDataEntry else { continue }
            
            if !isInBoundsX(entry: e, dataSet: set)
            {
                continue
            }
        
            context.setStrokeColor(set.highlightColor.cgColor)
            context.setLineWidth(set.highlightLineWidth)
            if set.highlightLineDashLengths != nil
            {
                context.setLineDash(phase: set.highlightLineDashPhase, lengths: set.highlightLineDashLengths!)
            }
            else
            {
                context.setLineDash(phase: 0.0, lengths: [])
            }

            let barHeightHalf = set.barHeight / 2.0
            
            if e.x > chartXMax * animator.phaseX
            {
                continue
            }
            
            let trans = dataProvider.getTransformer(forAxis: set.axisDependency)
            
            // Draw top left
            let topLeftPt = trans.pixelForValues(x: e.x1, y: e.y + barHeightHalf)
            high.setDraw(pt: topLeftPt)
            drawHighlightLines(context: context, point: topLeftPt, set: set)
            
            // Draw bottom right
            let bottomRightPt = trans.pixelForValues(x: e.x2, y: e.y - barHeightHalf)
            high.setDraw(pt: bottomRightPt)
            drawHighlightLines(context: context, point: bottomRightPt, set: set)
        }
        
        context.restoreGState()
    }

    /// Creates a nested array of empty subarrays each of which will be populated with NSUIAccessibilityElements.
    /// This is marked internal to support HorizontalBarChartRenderer as well.
    private func accessibilityCreateEmptyOrderedElements() -> [[NSUIAccessibilityElement]]
    {
        guard let chart = dataProvider as? LineChartView else { return [] }

        let dataSetCount = chart.lineData?.dataSetCount ?? 0

        return Array(repeating: [NSUIAccessibilityElement](),
                     count: dataSetCount)
    }

    /// Creates an NSUIAccessibleElement representing the smallest meaningful bar of the chart
    /// i.e. in case of a stacked chart, this returns each stack, not the combined bar.
    /// Note that it is marked internal to support subclass modification in the HorizontalBarChart.
    private func createAccessibleElement(withIndex idx: Int,
                                          container: LineChartView,
                                          dataSet: LineChartDataSet,
                                          dataSetIndex: Int,
                                          modifier: (NSUIAccessibilityElement) -> ()) -> NSUIAccessibilityElement
    {
        let element = NSUIAccessibilityElement(accessibilityContainer: container)
        let xAxis = container.xAxis

        guard let e = dataSet.entryForIndex(idx) else { return element }
        guard let dataProvider = dataProvider else { return element }

        // NOTE: The formatter can cause issues when the x-axis labels are consecutive ints.
        // i.e. due to the Double conversion, if there are more than one data set that are grouped,
        // there is the possibility of some labels being rounded up. A floor() might fix this, but seems to be a brute force solution.
        let label = xAxis.valueFormatter?.stringForValue(e.x, axis: xAxis) ?? "\(e.x)"

        let elementValueText = dataSet.valueFormatter.stringForValue(e.y,
                                                                      entry: e,
                                                                      dataSetIndex: dataSetIndex,
                                                                     viewPortHandler: viewPortHandler) 

        let dataSetCount = dataProvider.ganttData?.dataSetCount ?? -1
        let doesContainMultipleDataSets = dataSetCount > 1

        element.accessibilityLabel = "\(doesContainMultipleDataSets ? (dataSet.label ?? "")  + ", " : "") \(label): \(elementValueText)"

        modifier(element)

        return element
    }
}
