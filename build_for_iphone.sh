#!/bin/bash

# Скрипт для сборки MoodApp для iPhone
# Использование: ./build_for_iphone.sh

echo "🔨 Сборка MoodApp для iPhone..."

# Проверяем подключенные устройства
echo "📱 Проверяем подключенные устройства..."
xcrun xctrace list devices | grep -E "iPhone|iPad"

echo ""
echo "📋 Доступные команды:"
echo "1. Собрать для симулятора: xcodebuild -project MoodApp.xcodeproj -scheme MoodApp -destination 'platform=iOS Simulator,name=iPhone 16 Pro' build"
echo "2. Собрать для устройства: xcodebuild -project MoodApp.xcodeproj -scheme MoodApp -destination 'generic/platform=iOS' build"
echo "3. Установить на устройство: xcodebuild -project MoodApp.xcodeproj -scheme MoodApp -destination 'generic/platform=iOS' -archivePath ./MoodApp.xcarchive archive"
echo ""
echo "💡 Для тестирования на iPhone:"
echo "1. Подключите iPhone к Mac"
echo "2. Откройте Xcode"
echo "3. Выберите ваш iPhone в списке устройств"
echo "4. Нажмите Run (▶️)"
echo ""
echo "🔧 Настройки в Xcode:"
echo "- Bundle Identifier: com.yourname.MoodApp (замените yourname на ваше имя)"
echo "- Team: Выберите ваш Apple ID"
echo "- Signing: Automatic"

