Pod::Spec.new do |s|
  s.name             = 'home_screen_shortcut'
  s.version          = '0.1.0'
  s.summary          = 'Adds a quick action to the app icon that opens a link in the app.'
  s.homepage         = 'https://github.com/Razvoj-multiplatformskih-aplikacija-26/Rafstoran'
  s.author           = 'Rafstoran'
  s.source           = { :path => '.' }
  s.source_files     = 'home_screen_shortcut/Sources/home_screen_shortcut/**/*'
  s.dependency 'Flutter'
  s.platform         = :ios, '15.0'
  s.swift_version    = '5.0'
  s.pod_target_xcconfig = { 'DEFINES_MODULE' => 'YES', 'EXCLUDED_ARCHS[sdk=iphonesimulator*]' => 'i386' }
end
