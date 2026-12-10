require "json"

package = JSON.parse(File.read(File.join(__dir__, "package.json")))

Pod::Spec.new do |s|
  s.name         = "react-native-svga-player"
  s.version      = package["version"]
  s.summary      = package["description"]
  s.description  = <<-DESC
                  react-native-svga-player
                   DESC
  s.homepage     = "https://github.com/bang88/react-native-svga-player"
  s.license      = "MIT"
  s.authors      = { "bang88" => "sqibang@email.com" }
  s.platforms    = { :ios => "15.1" }
  s.source       = { :git => "https://github.com/bang88/react-native-svga-player.git", :tag => "#{s.version}" }

  s.source_files = "ios/**/*.{h,m,mm,swift}"
  # Vendored SVGAPlayer/Protobuf sources are for SwiftPM only (see
  # Package.swift); under CocoaPods the SVGAPlayer pod provides them.
  s.exclude_files = "ios/Vendor/**/*.{h,m,mm}"
  # RNSvgaPlayer.h imports C++ React Native headers, so keep it out of the
  # public module map (Swift/Clang would otherwise try to build it as plain C).
  s.private_header_files = ["ios/RNSvgaPlayer/RNSvgaPlayer.h", "ios/RNSvgaPlayer/RNSvgaPlayerImplDecls.h"]
  s.requires_arc = true

  s.dependency "SVGAPlayer"

  if defined?(install_modules_dependencies)
    install_modules_dependencies(s)
  else
    s.dependency "React-Core"
  end
end
