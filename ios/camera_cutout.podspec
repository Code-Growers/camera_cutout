Pod::Spec.new do |s|
  s.name = 'camera_cutout'
  s.version = '0.1.0'
  s.summary = 'Camera cutout geometry for Flutter.'
  s.description = 'Reads camera cutout bounds, safe insets, and drawable shape geometry.'
  s.homepage = 'https://github.com/Code-Growers/camera_cutout'
  s.license = { :file => '../LICENSE' }
  s.author = { 'Code Growers' => 'office@codegrowers.tech' }
  s.source = { :path => '.' }
  s.source_files = 'camera_cutout/Sources/camera_cutout/**/*.swift'
  s.dependency 'Flutter'
  s.platform = :ios, '13.0'
  s.pod_target_xcconfig = {
    'DEFINES_MODULE' => 'YES',
    'EXCLUDED_ARCHS[sdk=iphonesimulator*]' => 'i386'
  }
  s.swift_version = '5.9'
end
