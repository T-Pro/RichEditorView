//
//  SwiftUIRichEditor.swift
//  RichEditorView
//
//  Created by SwiftUI Integration
//

import SwiftUI
import UIKit

// MARK: - SwiftUI包装器

/// SwiftUI版本的富文本编辑器
/// 支持独立使用或与工具栏配合使用
@available(iOS 13.0, *)
public struct SwiftUIRichEditor: UIViewRepresentable {
    
    // MARK: - 绑定属性
    @Binding private var htmlContent: String
    @Binding private var isEditing: Bool
    
    // MARK: - 配置属性
    private let placeholder: String
    private let isScrollEnabled: Bool
    private let editingEnabled: Bool
    private let backgroundColor: UIColor
    private let onContentChange: ((String) -> Void)?
    private let onHeightChange: ((Int) -> Void)?
    private let onFocusChange: ((Bool) -> Void)?
    private let onEditorReady: ((RichEditorView) -> Void)?
    
    // MARK: - 初始化器
    
    /// 基本初始化器
    /// - Parameters:
    ///   - htmlContent: HTML内容的绑定
    ///   - isEditing: 编辑状态的绑定
    ///   - placeholder: 占位符文本
    ///   - isScrollEnabled: 是否允许滚动
    ///   - editingEnabled: 是否允许编辑
    ///   - backgroundColor: 背景颜色
    ///   - onContentChange: 内容变化回调
    ///   - onHeightChange: 高度变化回调
    ///   - onFocusChange: 焦点变化回调
    ///   - onEditorReady: 编辑器准备就绪回调
    public init(
        htmlContent: Binding<String>,
        isEditing: Binding<Bool> = .constant(false),
        placeholder: String = "请输入内容...",
        isScrollEnabled: Bool = true,
        editingEnabled: Bool = true,
        backgroundColor: UIColor = .systemBackground,
        onContentChange: ((String) -> Void)? = nil,
        onHeightChange: ((Int) -> Void)? = nil,
        onFocusChange: ((Bool) -> Void)? = nil,
        onEditorReady: ((RichEditorView) -> Void)? = nil
    ) {
        self._htmlContent = htmlContent
        self._isEditing = isEditing
        self.placeholder = placeholder
        self.isScrollEnabled = isScrollEnabled
        self.editingEnabled = editingEnabled
        self.backgroundColor = backgroundColor
        self.onContentChange = onContentChange
        self.onHeightChange = onHeightChange
        self.onFocusChange = onFocusChange
        self.onEditorReady = onEditorReady
    }
    
    // MARK: - UIViewRepresentable实现
    
    public func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    public func makeUIView(context: Context) -> RichEditorView {
        let editor = RichEditorView()
        
        // 基本配置
        editor.delegate = context.coordinator
        editor.placeholder = placeholder
        editor.isScrollEnabled = isScrollEnabled
        editor.editingEnabled = editingEnabled
        editor.setEditorBackgroundColor(backgroundColor)
        
        // 设置初始内容
        if !htmlContent.isEmpty {
            editor.html = htmlContent
        }
        
        // 通知编辑器已准备就绪
        onEditorReady?(editor)
        
        return editor
    }
    
    public func updateUIView(_ uiView: RichEditorView, context: Context) {
        // 更新内容（避免循环更新）
        if uiView.contentHTML != htmlContent {
            uiView.html = htmlContent
        }
        
        // 更新编辑状态
        if uiView.editingEnabled != editingEnabled {
            uiView.editingEnabled = editingEnabled
        }
        
        // 更新占位符
        if uiView.placeholder != placeholder {
            uiView.placeholder = placeholder
        }
    }
}

// MARK: - Coordinator
@available(iOS 13.0, *)
extension SwiftUIRichEditor {
    public class Coordinator: NSObject, RichEditorDelegate {
        var parent: SwiftUIRichEditor
        
        init(_ parent: SwiftUIRichEditor) {
            self.parent = parent
        }
        
        // MARK: - RichEditorDelegate方法
        
        public func richEditor(_ editor: RichEditorView, contentDidChange content: String) {
            // 更新绑定的HTML内容
            DispatchQueue.main.async {
                self.parent.htmlContent = content
                self.parent.onContentChange?(content)
            }
        }
        
        public func richEditor(_ editor: RichEditorView, heightDidChange height: Int) {
            DispatchQueue.main.async {
                self.parent.onHeightChange?(height)
            }
        }
        
        public func richEditorTookFocus(_ editor: RichEditorView) {
            DispatchQueue.main.async {
                self.parent.isEditing = true
                self.parent.onFocusChange?(true)
            }
        }
        
        public func richEditorLostFocus(_ editor: RichEditorView) {
            DispatchQueue.main.async {
                self.parent.isEditing = false
                self.parent.onFocusChange?(false)
            }
        }
        
        public func richEditorDidLoad(_ editor: RichEditorView) {
            // 编辑器加载完成
        }
        
        public func richEditor(_ editor: RichEditorView, shouldInteractWith url: URL) -> Bool {
            return true
        }
        
        public func richEditor(_ editor: RichEditorView, handle action: String) {
            // 处理自定义操作
        }
    }
}

// MARK: - SwiftUI工具栏包装器

/// SwiftUI版本的富文本编辑器工具栏
@available(iOS 13.0, *)
public struct SwiftUIRichEditorToolbar: UIViewRepresentable {
    
    // MARK: - 属性
    private let options: [RichEditorOption]
    private let barTintColor: UIColor?
    private weak var editor: RichEditorView?
    private let onTextColorChange: (() -> Void)?
    private let onBackgroundColorChange: (() -> Void)?
    private let onImageInsert: (() -> Void)?
    private let onLinkInsert: (() -> Void)?
    
    // MARK: - 初始化器
    
    /// 初始化工具栏
    /// - Parameters:
    ///   - options: 工具栏选项数组
    ///   - barTintColor: 工具栏背景色
    ///   - editor: 关联的编辑器
    ///   - onTextColorChange: 文字颜色变化回调
    ///   - onBackgroundColorChange: 背景颜色变化回调
    ///   - onImageInsert: 图片插入回调
    ///   - onLinkInsert: 链接插入回调
    public init(
        options: [RichEditorOption] = RichEditorDefaultOption.all,
        barTintColor: UIColor? = nil,
        editor: RichEditorView? = nil,
        onTextColorChange: (() -> Void)? = nil,
        onBackgroundColorChange: (() -> Void)? = nil,
        onImageInsert: (() -> Void)? = nil,
        onLinkInsert: (() -> Void)? = nil
    ) {
        self.options = options
        self.barTintColor = barTintColor
        self.editor = editor
        self.onTextColorChange = onTextColorChange
        self.onBackgroundColorChange = onBackgroundColorChange
        self.onImageInsert = onImageInsert
        self.onLinkInsert = onLinkInsert
    }
    
    // MARK: - UIViewRepresentable实现
    
    public func makeCoordinator() -> ToolbarCoordinator {
        ToolbarCoordinator(self)
    }
    
    public func makeUIView(context: Context) -> RichEditorToolbar {
        let toolbar = RichEditorToolbar()
        toolbar.options = options
        toolbar.delegate = context.coordinator
        toolbar.editor = editor
        
        if let barTintColor = barTintColor {
            toolbar.barTintColor = barTintColor
        }
        
        return toolbar
    }
    
    public func updateUIView(_ uiView: RichEditorToolbar, context: Context) {
        uiView.options = options
        uiView.editor = editor
        
        if let barTintColor = barTintColor {
            uiView.barTintColor = barTintColor
        }
    }
}

// MARK: - 工具栏Coordinator

@available(iOS 13.0, *)
extension SwiftUIRichEditorToolbar {
    public class ToolbarCoordinator: NSObject, RichEditorToolbarDelegate {
        var parent: SwiftUIRichEditorToolbar
        
        init(_ parent: SwiftUIRichEditorToolbar) {
            self.parent = parent
        }
        
        // MARK: - RichEditorToolbarDelegate方法
        
        public func richEditorToolbarChangeTextColor(_ toolbar: RichEditorToolbar) {
            parent.onTextColorChange?()
        }
        
        public func richEditorToolbarChangeBackgroundColor(_ toolbar: RichEditorToolbar) {
            parent.onBackgroundColorChange?()
        }
        
        public func richEditorToolbarInsertImage(_ toolbar: RichEditorToolbar) {
            parent.onImageInsert?()
        }
        
        public func richEditorToolbarInsertLink(_ toolbar: RichEditorToolbar) {
            parent.onLinkInsert?()
        }
    }
}

