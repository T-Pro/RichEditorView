RichEditorView
--------------
[![License: BSD 3](https://img.shields.io/badge/license-BSD3-blue.svg)](./LICENSE.md)
[![Cocoapods](https://img.shields.io/cocoapods/v/RichEditorView.svg)](http://cocoapods.org/pods/RichEditorView)
[![Carthage compatible](https://img.shields.io/badge/Carthage-compatible-4BC51D.svg)](https://github.com/Carthage/Carthage)

Special thanks to `cjwirth` (Caesar Wirth) for creating this project. The impact of his work on T-Pro has been invaluable. 
We are committed to maintaining this library and welcome contributions through pull requests.

RichEditorView is a simple, modular, drop-in UIView subclass for Rich Text Editing (`WKWebView` wrapper).

Written in Swift 5.x (Xcode 11.x)

Supports iOS 10 through SwiftPM, CocoaPods or Carthage.

Seen in Action
--------------
![Demo](./art/Demo.gif)

Just clone the project and open `RichEditorViewSample/RichEditorViewSample.xcworkspace` in Xcode.

Features
--------

![Toolbar Demo](./art/Toolbar.gif)

- [x] Bold
- [x] Italic
- [x] Subscript
- [x] Superscript
- [x] Strikethrough
- [x] Underline
- [x] Justify Left
- [x] Justify Center
- [x] Justify Right
- [x] Heading 1
- [x] Heading 2
- [x] Heading 3
- [x] Heading 4
- [x] Heading 5
- [x] Heading 6
- [x] Undo
- [x] Redo
- [x] Ordered List
- [x] Unordered List
- [x] Indent
- [x] Outdent
- [x] Insert Image
- [x] Insert Link
- [x] Text Color
- [x] Text Background Color

Installation
------------

### SwiftPM

Add https://github.com/T-Pro/RichEditorView as a Swift Package Repository in Xcode and add `RichEditorView` as a Swift Package to your project.

#### Cocoapods

If you have Cocoapods 0.36+ installed, you can use Cocoapods to include `RichEditorView` into your project.
Add the following to your `Podfile`:

```
pod "RichEditorView"
```

Note: the `use_frameworks!` is required for pods made in Swift.

#### Carthage

Add the following to your `Cartfile`:

```
github 'cjwirth/RichEditorView'
```

Using RichEditorView
--------------------

`RichEditorView` makes no assumptions about how you want to use it in your app. It is a plain `UIView` subclass, so you are free to use it wherever, however you want.

Most basic use:

```
editor = RichEditorView(frame: self.view.bounds)
editor.html = "<h1>My Awesome Editor</h1>Now I am editing in <em>style.</em>"
self.view.addSubview(editor)
```

### Editing Text

To change the styles of the currently selected text, you just call methods directly on the `RichEditorView`:
```Swift
editor.bold()
editor.italic()
editor.setTextColor(UIColor.red)
```

If you want to show the editing toolbar `RichEditorToolbar`, you will need to handle displaying it (`KeyboardManager.swift` in the sample project is a good start). But configuring it is as easy as telling it which options you want to enable, and telling it which `RichEditorView` to work on.

```Swift
let toolbar = RichEditorToolbar(frame: CGRectMake(0, 0, 320, 44))
toolbar.options = RichEditorDefaultOption.all
toolbar.editor = editor // Previously instantiated RichEditorView
```

Some actions require user feedback (such as select an image, choose a color, etc). In this cases you can conform to the `RichEditorToolbarDelegate` and react to these actions, and maybe display some custom UI. For example, from the sample project, we just select a random color:

```Swift
private func randomColor() -> UIColor {
    let colors = [
        UIColor.red,
        UIColor.orange,
        UIColor.yellow,
        UIColor.green,
        UIColor.blue,
        UIColor.purple
    ]

    let color = colors[Int(arc4random_uniform(UInt32(colors.count)))]
    return color
}

func richEditorToolbarChangeTextColor(toolbar: RichEditorToolbar) {
    let color = randomColor()
    toolbar.editor?.setTextColor(color)
}
```

#### Advanced Editing

If you need even more flexibility with your options, you can add completely custom actions, by either making an object that conforms the the `RichEditorOption` protocol, or configuring a `RichEditorOptionItem` object, and adding it to the toolbar's options:

```Swift
let clearAllItem = RichEditorOptionItem(image: UIImage(named: "clear"), title: "Clear") { toolbar in
    toolbar?.editor?.html = ""
    return
}
toolbar.options = [clearAllItem]
```

Using RichEditorView in SwiftUI
--------------------

`RichEditorView` can be easily integrated into your SwiftUI projects using the `SwiftUIRichEditor` and `SwiftUIRichEditorToolbar` wrappers.

Start by creating a state object to manage the editor's content and properties.


![SwiftUI](./art/SwiftUI.jpg)
```swift
import SwiftUI
import RichEditorView

class RichEditorState: ObservableObject {
    @Published var htmlContent: String = ""
    @Published var isEditing: Bool = false
    @Published var editorHeight: CGFloat = 0
    
    weak var editor: RichEditorView?
}
```

Then, in your SwiftUI `View`, you can use `SwiftUIRichEditor` and `SwiftUIRichEditorToolbar` as follows:

```swift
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
```


Acknowledgements
----------------

* Modernized by: C. Bess
* Caesar Wirth - cjwirth@gmail.com (original author)
* [wasabeef/richeditor-android](https://github.com/wasabeef/richeditor-android) - Android version of this library (Apache v2)
* [nnhubbard/ZSSRichTextEditor](https://github.com/nnhubbard/ZSSRichTextEditor) - Inspiration and Icons (MIT)

License
-------

RichEditorView is released under the BSD 3-Clause License. See [LICENSE.md](./LICENSE.md) for details.

Soli Deo gloria
