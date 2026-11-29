class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.693.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.693.0/aos-darwin-arm64"
    sha256 "875d4254412a0a0fb9feec543a0c3ce854a5d465e568a1e53ceb96ff6cd3d069"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.693.0/aoscompose-darwin-arm64"
      sha256 "875d4254412a0a0fb9feec543a0c3ce854a5d465e568a1e53ceb96ff6cd3d069"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.693.0/aosguard-darwin-arm64"
      sha256 "fe29ba2c6fdfcfecd81634b1a686122b33e4814909fc2570a78773c50cd1242e"
    end
    resource "aterm" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.693.0/aterm-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "f07daa4e0e8c2659592706099c212c50da574faa1f02f3ae85a82601b5a5afc5"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.693.0/aos-linux-amd64"
      sha256 "fea94f2258c4eff4d8a062f1532639a500a040ce1fd6ba9f9461dbd615c6f7af"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.693.0/aoscompose-linux-amd64"
        sha256 "fea94f2258c4eff4d8a062f1532639a500a040ce1fd6ba9f9461dbd615c6f7af"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.693.0/aosguard-linux-amd64"
        sha256 "2450251232ce1b3bb936953414dd49211796788893e7163e18165fe69f604d43"
      end
      resource "aterm" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.693.0/aterm-linux-amd64"
        sha256 "c8e3123ca3910e60b2fb0846eac21b4199f4f5f8cd8e413dd95c5a7da2d0c24b"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.693.0/aos-linux-arm64"
      sha256 "e3042e99d5296a9e3c6e75abc03d476eb3caa15a413ab5883f2cfa91614904e5"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.693.0/aoscompose-linux-arm64"
        sha256 "e3042e99d5296a9e3c6e75abc03d476eb3caa15a413ab5883f2cfa91614904e5"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.693.0/aosguard-linux-arm64"
        sha256 "9021c2067cedb5d8b518e4b66fbbe7d36835e7420ebf92b43da6f40a8231b060"
      end
      resource "aterm" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.693.0/aterm-linux-arm64"
        sha256 "9ba0f50e0f220229eda7256db5e31e477f12cb71a187d83f1c6e4ebe1780f373"
      end
    end
  end

  def install
    bin.install Dir["aos-*"].first => "aos"
    resource("aoscompose").stage { bin.install Dir["aoscompose-*"].first => "aoscompose" }
    bin.install_symlink bin/"aoscompose" => "aoscomposed"
    resource("aosguard").stage { bin.install Dir["aosguard-*"].first => "aosguard" }
    # macOS installs the signed bundle, whole (:nounzip) because a stage would
    # step into it, and links bin/aterm to its executable. See docs/aos-cli.md.
    if OS.mac?
      resource("aterm").stage do
        system "tar", "-xzf", Dir["*.tar.gz"].first, "-C", prefix
      end
      bin.install_symlink prefix/"Treehouse.app/Contents/MacOS/aterm"
    else
      resource("aterm").stage { bin.install Dir["aterm-*"].first => "aterm" }
    end
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/aos version")
    assert_match version.to_s, shell_output("#{bin}/aoscompose version")
    assert_match version.to_s, shell_output("#{bin}/aoscomposed version")
    assert_match version.to_s, shell_output("#{bin}/aosguard --version")
    assert_match version.to_s, shell_output("#{bin}/aterm --version")
  end
end
