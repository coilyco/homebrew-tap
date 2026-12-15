class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.960.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.960.0/aos-darwin-arm64"
    sha256 "793544f498167b7b206e1b2977152b03900d8b708ed64643a42fe20cea74296c"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.960.0/aoscompose-darwin-arm64"
      sha256 "793544f498167b7b206e1b2977152b03900d8b708ed64643a42fe20cea74296c"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.960.0/aosguard-darwin-arm64"
      sha256 "fe19f91999bd506cb97834e558231bc84e8162b4db9a8ced8419f2bbd1144a57"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.960.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "8ac82fce438363e39cdafb0f2462c0f216ffd347623c3cf7874063875ddabcf6"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.960.0/aos-linux-amd64"
      sha256 "1b856b854091abef6ff32a80802f541c02122341be20e83b2753ea51d0d8299b"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.960.0/aoscompose-linux-amd64"
        sha256 "1b856b854091abef6ff32a80802f541c02122341be20e83b2753ea51d0d8299b"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.960.0/aosguard-linux-amd64"
        sha256 "4b0e2d08f5f44a97d647ba6cd511063323aac057ddd1b280ffa640c67aa76842"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.960.0/treehouse-linux-amd64"
        sha256 "60325e354064823f0f9c5d17632dca8fc675e953d1f194f8b5475e78ea2e5b42"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.960.0/aos-linux-arm64"
      sha256 "cd5ea121c9bcd134a90eee86c6b42b234e6dbee135b47293d2cfdc7c725ef0ed"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.960.0/aoscompose-linux-arm64"
        sha256 "cd5ea121c9bcd134a90eee86c6b42b234e6dbee135b47293d2cfdc7c725ef0ed"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.960.0/aosguard-linux-arm64"
        sha256 "d579d61c4118401e8b0eb05a9a91dc101fdfc1835a0c279099d63cd29e71e8b9"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.960.0/treehouse-linux-arm64"
        sha256 "b854b59604dcd2cb34c7b6d01509008368000158eb1144d92d68e3cb2c671081"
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
