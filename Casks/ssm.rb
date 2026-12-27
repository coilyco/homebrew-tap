cask "ssm" do
  version "0.2.0"
  sha256 "86add17bd3139173db1e7968513edd6db6357be6459eecb2c557213390313baa"

  url "https://github.com/coilyco/ssm-app/releases/download/v#{version}/SSM-#{version}-arm64.zip"
  name "SSM"
  desc "Native app for AWS SSM Parameter Store"
  homepage "https://github.com/coilyco/ssm-app"

  depends_on arch: :arm64
  depends_on macos: :sonoma

  app "SSM.app"

  # Ad-hoc signed and not notarized, so Gatekeeper needs the quarantine flag cleared.
  postflight_steps do
    run "/usr/bin/xattr", args: ["-dr", "com.apple.quarantine", "{{appdir}}/SSM.app"]
  end

  zap trash: "~/Library/Preferences/me.coilysiren.ssm.plist"
end
