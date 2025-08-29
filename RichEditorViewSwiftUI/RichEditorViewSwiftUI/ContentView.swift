//
//  ContentView.swift
//  RichEditorViewSwiftUI
//
//  Created by yunning you on 2025/8/25.
//

import SwiftUI
import RichEditorView

struct ContentView: View {
    
    // Rich text editor state management
    @StateObject private var editorState = RichEditorState(
        htmlContent: """
        <ol>
            <li>This is the first line for testing styles.</li>
            <li><b>Bold this line.</b></li>
            <li><i>Make this line italic.</i></li>
            <li><u>Underline this one.</u></li>
            <li><s>Apply a strikethrough here.</s></li>
            <li>This is for subscript test: H<sub>2</sub>O.</li>
            <li>And this is for superscript test: E=mc<sup>2</sup>.</li>
            <li><font color="red">Let's test text color on this sentence.</font></li>
            <li><span style="background-color: yellow;">Now, let's try a background color.</span></li>
            <li><h1>Heading 1 will be applied here.</h1></li>
            <li><h2>This should be Heading 2.</h2></li>
            <li><h3>And here comes Heading 3.</h3></li>
            <li><p style="text-indent: 40px;">Indent this paragraph.</p></li>
            <li>This is a standard line.</li>
            <li>This is the fifteenth item in our list.</li>
            <li>A slightly longer sentence to check wrapping and alignment.</li>
            <li><p style="text-align: left;">Left align this text.</p></li>
            <li><p style="text-align: center;">Center align this text.</p></li>
            <li><p style="text-align: right;">Right align this text.</p></li>
            <li><a href="https://www.apple.com">Let's see how a hyperlink looks.</a></li>
            <li>This line contains some special characters: @#$%^&amp;*().</li>
            <li>A sentence with <b>multiple</b> <i>formats</i>.</li>
            <li>The twenty-third line to test scrolling behavior.</li>
            <li>Almost there, just one more line to go.</li>
            <li>This is the final line for testing!</li>
        </ol>
        """
    )
    
    // State variables for ColorPicker
    @State private var foregroundColor: Color = .black
    @State private var highlightColor: Color = .white
    
    // State variables to control color picker display
    @State private var showTextColorPicker: Bool = false
    @State private var showBackgroundColorPicker: Bool = false
    
    // Toolbar options configuration - using all available options
    private let toolbarOptions: [RichEditorDefaultOption] = RichEditorDefaultOption.all
        
    var body: some View {
        VStack(spacing: 0) {
            // Toolbar section wrapped in VStack
            VStack(spacing: 0) {
                SwiftUIRichEditorToolbar(
                    options: toolbarOptions,
                    barTintColor: .systemBackground,
                    editor: editorState.editor,
                    onTextColorChange: {
                        // Show text color picker
                        showTextColorPicker = true
                    },
                    onBackgroundColorChange: {
                        // Show background color picker
                        showBackgroundColorPicker = true
                    },
                    onImageInsert: {
                        // Handle image insertion
                        print("Image insertion")
                    },
                    onLinkInsert: {
                        // Handle link insertion
                        print("Link insertion")
                    }
                )
                .frame(height: 44)
                .background(
                    Rectangle()
                        .fill(Color(.systemBackground))
                        .overlay(
                            Rectangle()
                                .stroke(Color(.separator), lineWidth: 1)
                        )
                )
            }
            .padding(.horizontal, 16)
            .padding(.top, 8)
            .zIndex(1) // Ensure toolbar is always on top
            
            // Divider between toolbar and editor
            Divider()
                .padding(.horizontal, 16)
            
            // Editor section wrapped in VStack
            VStack(spacing: 0) {
                SwiftUIRichEditor(
                    htmlContent: $editorState.htmlContent,
                    isEditing: $editorState.isEditing,
                    placeholder: "Enter content...",
                    isScrollEnabled: true,
                    editingEnabled: true,
                    backgroundColor: .systemGray6,
                    onContentChange: { content in
                        print("Content changed: \(content)")
                    },
                    onHeightChange: { height in
                        editorState.editorHeight = CGFloat(height)
                    },
                    onEditorReady: { richEditor in
                        editorState.editor = richEditor
                    }
                )
                .background(Color(.systemGray6))
                .clipped() // Prevent content from overflowing its bounds
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 16)
            .zIndex(0) // Ensure editor is below the toolbar
        }
        .ignoresSafeArea(.keyboard, edges: .bottom)
        .onChange(of: foregroundColor) { newColor in
            // Update editor text color when foregroundColor changes
            editorState.editor?.setTextColor(UIColor(newColor))
        }
        .onChange(of: highlightColor) { newColor in
            // Update editor text background color when highlightColor changes
            editorState.editor?.setTextBackgroundColor(UIColor(newColor))
        }
        .sheet(isPresented: $showTextColorPicker) {
            NavigationView {
                VStack {
                    ColorPicker("Select Text Color", selection: $foregroundColor)
                        .padding()
                    Spacer()
                }
                .navigationTitle("Text Color")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Button("Done") {
                            showTextColorPicker = false
                        }
                    }
                }
            }
        }
        .sheet(isPresented: $showBackgroundColorPicker) {
            NavigationView {
                VStack {
                    ColorPicker("Select Background Color", selection: $highlightColor)
                        .padding()
                    Spacer()
                }
                .navigationTitle("Background Color")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Button("Done") {
                            showBackgroundColorPicker = false
                        }
                    }
                }
            }
        }
    }
}

#Preview {
    ContentView()
}
