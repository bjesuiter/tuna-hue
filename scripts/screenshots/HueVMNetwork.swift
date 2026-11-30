import Foundation
import Security

enum HueNetwork {
  static func bridgeCertificates() throws -> String {
    guard let path = ProcessInfo.processInfo.environment["TUNA_HUE_DISCOVERY_CA_PEM"], !path.isEmpty else {
      throw HueError.configuration("The screenshot VM requires a mock bridge CA.")
    }
    return try String(contentsOfFile: path, encoding: .utf8)
  }

  static func discover() async throws -> (Data, URLResponse) {
    guard let url = URL(string: "https://127.0.0.1/__mock/discovery") else { throw HueError.response }
    let delegate = try MockDiscoveryTrust(pem: bridgeCertificates())
    let session = URLSession(configuration: .ephemeral, delegate: delegate, delegateQueue: nil)
    defer { session.finishTasksAndInvalidate() }
    return try await session.data(for: URLRequest(url: url, timeoutInterval: 8))
  }
}

private final class MockDiscoveryTrust: NSObject, URLSessionTaskDelegate, Sendable {
  private let anchor: SecCertificate

  init(pem: String) throws {
    guard let der = Data(base64Encoded: pem.split(whereSeparator: \.isNewline)
      .filter { !$0.hasPrefix("-----") }.joined()),
      let anchor = SecCertificateCreateWithData(nil, der as CFData) else {
      throw HueError.configuration("Could not read the screenshot VM’s mock bridge CA.")
    }
    self.anchor = anchor
  }

  func urlSession(
    _ session: URLSession, didReceive challenge: URLAuthenticationChallenge,
    completionHandler: @escaping (URLSession.AuthChallengeDisposition, URLCredential?) -> Void
  ) {
    guard challenge.protectionSpace.authenticationMethod == NSURLAuthenticationMethodServerTrust,
          challenge.protectionSpace.host == "127.0.0.1",
          let trust = challenge.protectionSpace.serverTrust,
          SecTrustSetAnchorCertificates(trust, [anchor] as CFArray) == errSecSuccess,
          SecTrustSetAnchorCertificatesOnly(trust, true) == errSecSuccess,
          SecTrustSetNetworkFetchAllowed(trust, false) == errSecSuccess,
          SecTrustEvaluateWithError(trust, nil) else {
      completionHandler(.cancelAuthenticationChallenge, nil)
      return
    }
    completionHandler(.useCredential, URLCredential(trust: trust))
  }

  func urlSession(
    _ session: URLSession, task: URLSessionTask, willPerformHTTPRedirection response: HTTPURLResponse,
    newRequest request: URLRequest, completionHandler: @escaping (URLRequest?) -> Void
  ) {
    completionHandler(nil)
  }
}
