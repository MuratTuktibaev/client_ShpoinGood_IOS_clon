platform :ios, '12.0'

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
  pod 'maskedTextField'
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
  # pod 'YandexMobileMetrica/Dynamic', '4.4.0'
  
  # Facebook
  # pod 'FBSDKCoreKit/Swift'
  pod 'FBSDKCoreKit', '~> 17.3.0'
  pod 'FBSDKLoginKit', '~> 17.3.0'
  pod 'FBSDKShareKit', '~> 17.3.0'
  pod 'FBAudienceNetwork', '~> 6.12.0'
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
                  config.build_settings['IPHONEOS_DEPLOYMENT_TARGET'] = '12.0'
                  config.build_settings['CODE_SIGN_STYLE'] = "Automatic"
                  config.build_settings['DEVELOPMENT_TEAM'] = 'P4F4ZP88LF'
                  #config.build_settings['ONLY_ACTIVE_ARCH'] = 'NO'
                  #config.build_settings['BUILD_LIBRARY_FOR_DISTRIBUTION'] = 'YES'
               end
          end
   end
   installer.pods_project.build_configurations.each do |config|
          config.build_settings["EXCLUDED_ARCHS[sdk=iphonesimulator*]"] = "arm64"
    end
end
