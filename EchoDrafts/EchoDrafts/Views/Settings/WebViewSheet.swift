import SwiftUI
import WebKit

struct WebViewSheet: View {
    
    let title: String
    let url: String
    @Environment(\.dismiss) private var dismiss
    @State private var isLoading = true
    
    var body: some View {
        ZStack {
            Color(hex: "0D1B2A")
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                headerSection
                
                ZStack {
                    WebView(url: URL(string: url)!, isLoading: $isLoading)
                    
                    if isLoading {
                        loadingView
                    }
                }
            }
        }
    }
    
    private var headerSection: some View {
        HStack {
            Text(title)
                .font(.custom("Avenir-Heavy", size: 18))
                .foregroundColor(.white)
            
            Spacer()
            
            Button {
                dismiss()
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white.opacity(0.7))
                    .frame(width: 36, height: 36)
                    .background(Color.white.opacity(0.1))
                    .clipShape(Circle())
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
        .background(Color(hex: "0D1B2A"))
    }
    
    private var loadingView: some View {
        VStack(spacing: 16) {
            ProgressView()
                .progressViewStyle(CircularProgressViewStyle(tint: Color(hex: "FFD700")))
                .scaleEffect(1.2)
            
            Text("Loading...")
                .font(.custom("Avenir-Medium", size: 14))
                .foregroundColor(.white.opacity(0.6))
        }
    }
}

struct WebView: UIViewRepresentable {
    
    let url: URL
    @Binding var isLoading: Bool
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    func makeUIView(context: Context) -> WKWebView {
        let webView = WKWebView()
        webView.navigationDelegate = context.coordinator
        webView.backgroundColor = UIColor(Color(hex: "0D1B2A"))
        webView.isOpaque = false
        webView.load(URLRequest(url: url))
        return webView
    }
    
    func updateUIView(_ uiView: WKWebView, context: Context) {}
    
    class Coordinator: NSObject, WKNavigationDelegate {
        var parent: WebView
        
        init(_ parent: WebView) {
            self.parent = parent
        }
        
        func webView(_ webView: WKWebView, didStartProvisionalNavigation navigation: WKNavigation!) {
            parent.isLoading = true
        }
        
        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
            parent.isLoading = false
        }
        
        func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
            parent.isLoading = false
        }
    }
}

#Preview {
    WebViewSheet(title: "Privacy Policy", url: "https://google.com")
}
