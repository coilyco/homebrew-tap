class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.716.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.716.0/aos-darwin-arm64"
    sha256 "888bc72972ef3c813c835fb6e7d6d98485765db6d0e900b497f8926f16592337"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.716.0/aoscompose-darwin-arm64"
      sha256 "888bc72972ef3c813c835fb6e7d6d98485765db6d0e900b497f8926f16592337"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.716.0/aosguard-darwin-arm64"
      sha256 "909df7a04de781e6e76f34523228b2c214496a846e3d9985fe32d336f17c4242"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.716.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "c18228cae08e08e7d7553871163a39238f338f7c35312d5e38eaf25c12e348a2"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.716.0/aos-linux-amd64"
      sha256 "d10433f2a09fcd35f5201c0bacbd9f0ddf023fb6dd6c356681c07b2d7c34fb1e"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.716.0/aoscompose-linux-amd64"
        sha256 "d10433f2a09fcd35f5201c0bacbd9f0ddf023fb6dd6c356681c07b2d7c34fb1e"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.716.0/aosguard-linux-amd64"
        sha256 "37310e900b6fe582eaa19dd33d8bc265053dd4efb736810ff8b468ae33cb65bf"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.716.0/treehouse-linux-amd64"
        sha256 "9a1dc59f2d7930c0bd8d70cb26c6d5e3da86bc78fc475a93818c9adc8fe2a324"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.716.0/aos-linux-arm64"
      sha256 "f518d389396634bbd2837bf2c465e6741282ab5898b62952142149283ca86c2c"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.716.0/aoscompose-linux-arm64"
        sha256 "f518d389396634bbd2837bf2c465e6741282ab5898b62952142149283ca86c2c"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.716.0/aosguard-linux-arm64"
        sha256 "dc930b1cfffd44e5c42fd6b0cbdec72d8797f2dee5dad16e0d18d08b46409e92"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.716.0/treehouse-linux-arm64"
        sha256 "32eb1ad194fea405e7f6bbb6129acfcf4f40f0a72907f5d86724ac13f9b66ef2"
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
