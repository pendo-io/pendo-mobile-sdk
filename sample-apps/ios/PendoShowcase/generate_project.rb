#!/usr/bin/env ruby
# Regenerates PendoShowcase.xcodeproj from the files on disk.
#
#   gem install xcodeproj
#   ruby generate_project.rb
#
# You only need this after adding/removing source files outside Xcode. The generated
# project is committed, so opening PendoShowcase.xcodeproj works without running it.
require 'xcodeproj'

ROOT = __dir__
PROJECT_PATH = File.join(ROOT, 'PendoShowcase.xcodeproj')
APP = 'PendoShowcase'
DEPLOYMENT_TARGET = '16.0'
PENDO_PACKAGE_URL = 'https://github.com/pendo-io/pendo-mobile-sdk'
PENDO_MIN_VERSION = '3.15.3'

FileUtils.rm_rf(PROJECT_PATH)
project = Xcodeproj::Project.new(PROJECT_PATH, false, 56)
project.root_object.compatibility_version = 'Xcode 14.0'
project.root_object.attributes['LastSwiftUpdateCheck'] = '1600'
project.root_object.attributes['LastUpgradeCheck'] = '1600'

target = project.new_target(:application, APP, :ios, DEPLOYMENT_TARGET)
# Drop the default Foundation.framework link; Swift links system frameworks automatically.
target.frameworks_build_phase.files.dup.each { |f| f.remove_from_project }
project.frameworks_group.clear

# --- Files -----------------------------------------------------------------
config_group = project.main_group.new_group('Config', 'Config')
xcconfig_ref = config_group.new_reference('Pendo.xcconfig')

app_group = project.main_group.new_group(APP, APP)

def add_tree(group, dir, target)
  Dir.children(dir).sort.each do |name|
    next if name.start_with?('.')
    path = File.join(dir, name)
    if name.end_with?('.xcassets')
      ref = group.new_reference(name)
      target.resources_build_phase.add_file_reference(ref)
    elsif File.directory?(path)
      add_tree(group.new_group(name, name), path, target)
    elsif name.end_with?('.swift')
      ref = group.new_reference(name)
      target.source_build_phase.add_file_reference(ref)
    else
      group.new_reference(name) # e.g. Info.plist: referenced, not copied
    end
  end
end
add_tree(app_group, File.join(ROOT, APP), target)

project.main_group.new_reference('README.md')

# --- Pendo SDK via Swift Package Manager -----------------------------------
package = project.new(Xcodeproj::Project::Object::XCRemoteSwiftPackageReference)
package.repositoryURL = PENDO_PACKAGE_URL
package.requirement = { 'kind' => 'upToNextMajorVersion', 'minimumVersion' => PENDO_MIN_VERSION }
project.root_object.package_references << package

product = project.new(Xcodeproj::Project::Object::XCSwiftPackageProductDependency)
product.package = package
product.product_name = 'Pendo'
target.package_product_dependencies << product

build_file = project.new(Xcodeproj::Project::Object::PBXBuildFile)
build_file.product_ref = product
target.frameworks_build_phase.files << build_file

# --- Build settings --------------------------------------------------------
target.build_configurations.each do |config|
  config.base_configuration_reference = xcconfig_ref
  s = config.build_settings
  s['PRODUCT_NAME'] = '$(TARGET_NAME)'
  s['PRODUCT_BUNDLE_IDENTIFIER'] = 'io.pendo.sample.showcase'
  s['INFOPLIST_FILE'] = "#{APP}/Resources/Info.plist"
  s['GENERATE_INFOPLIST_FILE'] = 'NO'
  s['MARKETING_VERSION'] = '1.0.0'
  s['CURRENT_PROJECT_VERSION'] = '1'
  s['SWIFT_VERSION'] = '5.0'
  s['TARGETED_DEVICE_FAMILY'] = '1,2'
  s['IPHONEOS_DEPLOYMENT_TARGET'] = DEPLOYMENT_TARGET
  s['ASSETCATALOG_COMPILER_APPICON_NAME'] = 'AppIcon'
  s['ASSETCATALOG_COMPILER_GLOBAL_ACCENT_COLOR_NAME'] = 'AccentColor'
  s['CODE_SIGN_STYLE'] = 'Automatic'
  s['DEVELOPMENT_TEAM'] = ''
  s['ENABLE_PREVIEWS'] = 'YES'
  s['SUPPORTS_MACCATALYST'] = 'NO'
  s['LD_RUNPATH_SEARCH_PATHS'] = ['$(inherited)', '@executable_path/Frameworks']
  s['SWIFT_ACTIVE_COMPILATION_CONDITIONS'] = config.name == 'Debug' ? 'DEBUG $(inherited)' : '$(inherited)'
end

project.build_configurations.each do |config|
  config.build_settings['IPHONEOS_DEPLOYMENT_TARGET'] = DEPLOYMENT_TARGET
  config.build_settings['SWIFT_VERSION'] = '5.0'
end

project.save

# --- Shared scheme ---------------------------------------------------------
scheme = Xcodeproj::XCScheme.new
scheme.add_build_target(target)
scheme.set_launch_target(target)
scheme.save_as(PROJECT_PATH, APP, true)

puts "Generated #{PROJECT_PATH}"
