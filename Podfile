platform :ios, '15.0'

target 'client' do
  
  use_frameworks!
  
  # Анимация иконок (Apache 2.0)
  #pod 'lottie-ios', '2.5.3'
  # Диаграммы (Apache 2.0)
  # pod 'Charts'
  # Карты (Apache 2.0)
  pod 'GoogleMaps', '4.2.0'
  # Кластеры на карте (Apache 2.0)
  pod 'Google-Maps-iOS-Utils', '4.1.0'
  # Результаты прогресса загрузки
  pod 'ProgressHUD'
  # Результат прогресса загрузки видео, звука, картинок (MIT)
  #pod 'MBProgressHUD'
  # Запись звука
  #pod 'IQAudioRecorderController'
  # Разворачивание и показ картинки (MIT)
  #pod 'IDMPhotoBrowser'
  # Выбор картинки из списка картинок или фотографирование (MIT)
  pod 'ImagePicker', :git => 'https://github.com/hyperoslo/ImagePicker.git'
  # Работа с KeyChain (MIT)
  pod 'SwiftKeychainWrapper'
  # Crop Photo (MIT)
  pod 'IGRPhotoTweaks'
  # Кручение картинки (MIT)
  pod 'HorizontalDial'
  # QR считыватель и генератор (MIT)
  #pod 'QRCoder'
  # GIF анимация (MIT)
  pod 'SwiftyGif'
  # Шифрование/Дешифрование (NO ASSERTION)
  # pod 'CryptoSwift'
  # Листание страниц типа TabLayout (MIT)
  pod 'XLPagerTabStrip'
  # Маска для поля ввода (MIT)
  # pod 'maskedTextField'
  #pod 'JMMaskTextField-Swift'
  # Ripple Effect (MIT)
  pod 'RippleEffect'
  # CollectionView Infinity (MIT)
  pod 'InfiniteScrolling'
  # RadioButton (MIT)
  #pod 'DLRadioButton'
  # SVG (MIT)
  #pod 'SwiftSVG', '~> 2.0'
  # Всплывающая снизу панель (MIT)
  # pod 'SlideUpPanel'
  # pod 'CTSlidingUpPanel'
  # pod 'UBottomSheet'
  # pod 'OverlayContainer'
  pod 'BonsaiController'
  # Pin View (MIT)
  pod 'SVPinView', '~> 1.0'
  
  #pod 'APNSUtilAppExtension'
  
  # FCM
  pod 'Firebase/Core'
  pod 'Firebase/Messaging', '10.10.0' # 9.6.0
  
  # AppMetrica
  # pod 'AppMetricaCore', '~> 5.15.0'
  
  
  # Facebook
  # pod 'FBSDKCoreKit/Swift'
  pod 'FBSDKCoreKit'
  pod 'FBSDKLoginKit'
  pod 'FBSDKShareKit'
  pod 'FBSDKGamingServicesKit'
  # pod 'FBAudienceNetwork'
  # pod 'FBSDKGamingServiceKit', '~> 8.0.0'
  #  pod 'FacebookSDK', '~> 17.1.0'
  #  pod 'FacebookSDK/LoginKit', '~> 17.1.0'
  #  pod 'FacebookSDK/ShareKit', '~> 17.1.0'
  #  pod 'FacebookSDK/PlacesKit', '~> 17.1.0'
  #  pod 'FBSDKMessengerShareKit', '~> 17.1.0'
  
  # FlexLayout (MIT)
  pod 'FlexLayout'
  pod 'SnapKit'
  pod 'PanModal'
  pod 'FSPagerView'
  pod 'Kingfisher'
  pod 'IQKeyboardManagerSwift'
  
  
end

post_install do |installer|
  installer.generated_projects.each do |project|
    project.targets.each do |target|
      target.build_configurations.each do |config|
        config.build_settings['IPHONEOS_DEPLOYMENT_TARGET'] = '15.0'
        config.build_settings['CODE_SIGN_STYLE'] = "Automatic"
        config.build_settings['DEVELOPMENT_TEAM'] = 'P4F4ZP88LF'
        #config.build_settings['ONLY_ACTIVE_ARCH'] = 'NO'
        #config.build_settings['BUILD_LIBRARY_FOR_DISTRIBUTION'] = 'YES'
      end
    end
  end
  
  # Disable bitcode for all frameworks to fix App Store validation
  installer.pods_project.targets.each do |target|
    target.build_configurations.each do |config|
      config.build_settings['IPHONEOS_DEPLOYMENT_TARGET'] = '15.0'
      config.build_settings['ENABLE_BITCODE'] = 'NO'
      
      # Fix Swift coroutines linker error for specific targets
      if target.name.start_with?('FB') || target.name.start_with?('FBAudienceNetwork')
        config.build_settings['BUILD_LIBRARY_FOR_DISTRIBUTION'] = 'YES'
        config.build_settings['SWIFT_EMIT_LOC_STRINGS'] = 'NO'
        config.build_settings['SWIFT_OPTIMIZATION_LEVEL'] = '-Onone'
        config.build_settings['SWIFT_VERSION'] = '5.0'
        config.build_settings['LIBRARY_SEARCH_PATHS'] = '$(inherited)'
        config.build_settings['OTHER_LDFLAGS'] = '$(inherited) -lc++'
      end
    end
    
    # Patch PanModal to persist changes across pod installs
    puts "Patching PanModal..."
    
    # Fix 1: PanContainerView frame check in PanModalPresentationController
    controller_path = "Pods/PanModal/PanModal/Controller/PanModalPresentationController.swift"
    if File.exist?(controller_path)
      content = File.read(controller_path)
      patch = "        if self.panContainerView.frame == .zero {\n            self.adjustPresentedViewFrame()\n        }"
      # Check if patch is already applied (loose check)
      unless content.include?("if self.panContainerView.frame == .zero")
        # Target the guard statement in presentationTransitionWillBegin
        # We look for the exact string from the file
        target = "guard let containerView = containerView\n            else { return }"
        
        if content.include?(target)
          content = content.sub(target, "#{target}\n\n#{patch}")
          require 'fileutils'
          FileUtils.chmod("+w", controller_path)
          File.write(controller_path, content)
          puts "Patched PanModalPresentationController.swift"
        else
          puts "Warning: Could not find insertion point in PanModalPresentationController.swift"
        end
        else
        puts "PanModalPresentationController.swift already patched"
      end
    end
    
    # Fix 2: Ensure delegate is set in PanModalPresentationDelegate
    delegate_path = "Pods/PanModal/PanModal/Delegate/PanModalPresentationDelegate.swift"
    if File.exist?(delegate_path)
      content = File.read(delegate_path)
      unless content.include?("controller.delegate = self")
        target = "return controller"
        if content.include?(target)
          content = content.sub(target, "controller.delegate = self\n        return controller")
          require 'fileutils'
          FileUtils.chmod("+w", delegate_path)
          File.write(delegate_path, content)
          puts "Patched PanModalPresentationDelegate.swift"
        else
          puts "Warning: Could not find return statement in PanModalPresentationDelegate.swift"
        end
        else
        puts "PanModalPresentationDelegate.swift already has delegate set"
      end
    end
  end
  # Patch InfiniteScrolling
  puts "Patching InfiniteScrolling..."
  patch_file = "InfiniteScrollingBehaviour_Patch.swift"
  target_file = "Pods/InfiniteScrolling/InfiniteScrolling/Classes/InfiniteScrollingBehaviour.swift"
  if File.exist?(patch_file) && File.exist?(target_file)
    require 'fileutils'
    FileUtils.chmod("+w", target_file)
    FileUtils.cp(patch_file, target_file)
    puts "Patched InfiniteScrollingBehaviour.swift from local patch file"
  end
end
