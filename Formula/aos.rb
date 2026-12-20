class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1032.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1032.0/aos-darwin-arm64"
    sha256 "8b4074e8660509040a6e331319156177147d9e37045b2d98220714e394a72f13"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1032.0/aoscompose-darwin-arm64"
      sha256 "8b4074e8660509040a6e331319156177147d9e37045b2d98220714e394a72f13"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1032.0/aosguard-darwin-arm64"
      sha256 "b2ac6eb0fd9078734b5d05d093902a483736d3452e515dbae2a98f6aeb215f44"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1032.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "78b6973914c7c0dc8ebbb7ad0de6a55c60832fc009c74dc9f873666c28b7e210"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1032.0/aos-linux-amd64"
      sha256 "4f19b94b6e7e97840624045869687172437e564a4538e043a2a10f3a1306bf3a"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1032.0/aoscompose-linux-amd64"
        sha256 "4f19b94b6e7e97840624045869687172437e564a4538e043a2a10f3a1306bf3a"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1032.0/aosguard-linux-amd64"
        sha256 "37c942fe9666f545b0a72c55cafa9addbe884a393db560f0113786caf676758e"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1032.0/treehouse-linux-amd64"
        sha256 "573e4771d00ed975d094b85efe0da98f8abed7b45732502b029f4642d2ec0c2a"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1032.0/aos-linux-arm64"
      sha256 "f1931591f4d2a3ba2380ba5e6d9bf21d9875a60fd1ab8ce025bdac641a433b30"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1032.0/aoscompose-linux-arm64"
        sha256 "f1931591f4d2a3ba2380ba5e6d9bf21d9875a60fd1ab8ce025bdac641a433b30"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1032.0/aosguard-linux-arm64"
        sha256 "4bb81ee9c241bfb69379244644435579850f0473c5f9e6f28a3b8b64190448f5"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1032.0/treehouse-linux-arm64"
        sha256 "c7e6e4f136937b6d07b75d1c4b26378d43b34b27380909ebffeba89eed37677d"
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
