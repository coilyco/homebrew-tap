class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.829.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.829.0/aos-darwin-arm64"
    sha256 "efe15b2e384f5b366030ed0ed5281f5bca26986ea5fa10e69e23f205a5b2ae2e"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.829.0/aoscompose-darwin-arm64"
      sha256 "efe15b2e384f5b366030ed0ed5281f5bca26986ea5fa10e69e23f205a5b2ae2e"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.829.0/aosguard-darwin-arm64"
      sha256 "a1319eb407706307ee9428b17222dda1f84f3cec036d6efe882ec99aa0841ab9"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.829.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "fc1b863232c1e8a8f5158f9c101e710a7fd67cbd4a57283f19bf31aec00b81a3"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.829.0/aos-linux-amd64"
      sha256 "6e88349a82ffa07a4550db90715119957eced5293bab9e96a781e51098fba808"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.829.0/aoscompose-linux-amd64"
        sha256 "6e88349a82ffa07a4550db90715119957eced5293bab9e96a781e51098fba808"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.829.0/aosguard-linux-amd64"
        sha256 "9b41b91521b96b8dd9523d59981fc4310d3ad909ff29f9f0eebc181b2d8b7d52"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.829.0/treehouse-linux-amd64"
        sha256 "6682e781ed8584cca63499cf4a26011c756fafd6a0c96a1483b6401c4e38cd3e"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.829.0/aos-linux-arm64"
      sha256 "5fd329f1dd5744fc3061e1955c2bb81dd2e99c491ff3f5b6e1745b29badc496e"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.829.0/aoscompose-linux-arm64"
        sha256 "5fd329f1dd5744fc3061e1955c2bb81dd2e99c491ff3f5b6e1745b29badc496e"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.829.0/aosguard-linux-arm64"
        sha256 "f86cb6c59cf7d0873af7aa1cb7bc3b7578956ddb769f59d4fbf9751931f5f37c"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.829.0/treehouse-linux-arm64"
        sha256 "147e9e6d6e3790e45a5a833e7612aeec8cae158faa0467ab128a932ca4aaafc7"
      end
    end
  end

  def install
    bin.install Dir["aos-*"].first => "aos"
    resource("aoscompose").stage { bin.install Dir["aoscompose-*"].first => "aoscompose" }
    bin.install_symlink bin/"aoscompose" => "aoscomposed"
    resource("aosguard").stage { bin.install Dir["aosguard-*"].first => "aosguard" }
    # macOS installs the signed bundle, whole (:nounzip) because a stage would
    # step into it, and links bin/treehouse to its executable. See docs/aos-cli.md.
    if OS.mac?
      resource("treehouse").stage do
        system "tar", "-xzf", Dir["*.tar.gz"].first, "-C", prefix
      end
      bin.install_symlink prefix/"Treehouse.app/Contents/MacOS/treehouse"
    else
      resource("treehouse").stage { bin.install Dir["treehouse-*"].first => "treehouse" }
    end
    # aterm is the old name, kept for one release window (COI-3950).
    bin.install_symlink bin/"treehouse" => "aterm"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/aos version")
    assert_match version.to_s, shell_output("#{bin}/aoscompose version")
    assert_match version.to_s, shell_output("#{bin}/aoscomposed version")
    assert_match version.to_s, shell_output("#{bin}/aosguard --version")
    assert_match version.to_s, shell_output("#{bin}/treehouse --version")
    assert_match version.to_s, shell_output("#{bin}/aterm --version")
  end
end
