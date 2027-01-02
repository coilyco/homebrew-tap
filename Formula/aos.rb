class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1198.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1198.0/aos-darwin-arm64"
    sha256 "8898b9feca009cd5a03e6e805ec7f8312928424a223e424a1c1022ed5f17d64a"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1198.0/aoscompose-darwin-arm64"
      sha256 "8898b9feca009cd5a03e6e805ec7f8312928424a223e424a1c1022ed5f17d64a"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1198.0/aosguard-darwin-arm64"
      sha256 "7df7d254d3e8ab998639d3bf0b106df077b2e05f218995c6109b75442d568a5d"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1198.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "dddf067458b254840ee9af4c4ed4ef83a2015a7eff257798d16d292b9accf49d"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1198.0/aos-linux-amd64"
      sha256 "5892715e2f404207336ea4aeb81afc5a7c35057bac8c9c42b30dd4b8c49e2460"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1198.0/aoscompose-linux-amd64"
        sha256 "5892715e2f404207336ea4aeb81afc5a7c35057bac8c9c42b30dd4b8c49e2460"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1198.0/aosguard-linux-amd64"
        sha256 "3a5781bac3f903360ceb884e86d98f03db5e09ec7fe980f2cd87d9a0cb5c6e85"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1198.0/treehouse-linux-amd64"
        sha256 "6e9345e568d1f99ce859039453131814e2a0287689893ea6c0a59542a6df84f9"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1198.0/aos-linux-arm64"
      sha256 "8fd0bb7c90234519f8f86f45d6303341ace05f2aacce59c86fdc87cec2688572"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1198.0/aoscompose-linux-arm64"
        sha256 "8fd0bb7c90234519f8f86f45d6303341ace05f2aacce59c86fdc87cec2688572"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1198.0/aosguard-linux-arm64"
        sha256 "6ea134240a91fb81819dfde469f0e5cf4e74d69d9a2c36c4fcf8ac5c1cfb2d45"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1198.0/treehouse-linux-arm64"
        sha256 "e667163668d92a5603f20dfdf9e63c4a2b4402d601d9996ee8e0bf16bece89e3"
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
    # treectl is the command. treehouse and aterm are its aliases (COI-3338).
    bin.install_symlink bin/"treehouse" => "treectl"
    bin.install_symlink bin/"treehouse" => "aterm"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/aos version")
    assert_match version.to_s, shell_output("#{bin}/aoscompose version")
    assert_match version.to_s, shell_output("#{bin}/aoscomposed version")
    assert_match version.to_s, shell_output("#{bin}/aosguard --version")
    assert_match version.to_s, shell_output("#{bin}/treectl --version")
    assert_match version.to_s, shell_output("#{bin}/treehouse --version")
    assert_match version.to_s, shell_output("#{bin}/aterm --version")
  end
end
