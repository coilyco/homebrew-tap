cask "ssm" do
  version "0.3.0"
  sha256 "83554387f9f8968ed23efd6eeb9b99f33180cf4089384c5857ddcb21d113be88"

  url "https://github.com/coilyco/ssm-app/releases/download/v#{version}/SSM-#{version}-universal.zip"
  name "SSM"
  desc "Native app for AWS SSM Parameter Store"
  homepage "https://github.com/coilyco/ssm-app"

  depends_on macos: :sonoma

  app "SSM.app"

  # Ad-hoc signed and not notarized, so Gatekeeper needs the quarantine flag cleared.
  postflight_steps do
    run "/usr/bin/xattr", args: ["-dr", "com.apple.quarantine", "{{appdir}}/SSM.app"]
  end

  zap trash: "~/Library/Preferences/me.coilysiren.ssm.plist"
end
