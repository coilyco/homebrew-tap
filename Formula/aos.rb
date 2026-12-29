class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1166.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1166.0/aos-darwin-arm64"
    sha256 "e24077376cabe67af05f3a281b075f7f159f57d398bbb2992d38041f915d3640"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1166.0/aoscompose-darwin-arm64"
      sha256 "e24077376cabe67af05f3a281b075f7f159f57d398bbb2992d38041f915d3640"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1166.0/aosguard-darwin-arm64"
      sha256 "aa657013a9fbd7f896d0852eff48cd1872e0c109da2169deeb971ae0bea9bda6"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1166.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "6d5f13102927f1bb525fe7e9fd3b9ad7f91cbd2aaf7ec61f189e48c7716837a0"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1166.0/aos-linux-amd64"
      sha256 "3cf7bb2e5f34195ddafbd316cb5f3025c2c643c908d76ba02b22f02d09848ede"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1166.0/aoscompose-linux-amd64"
        sha256 "3cf7bb2e5f34195ddafbd316cb5f3025c2c643c908d76ba02b22f02d09848ede"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1166.0/aosguard-linux-amd64"
        sha256 "b0f4335d905fda398abb8fcaa0565667984753e35cc9358ff8802f415a34d317"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1166.0/treehouse-linux-amd64"
        sha256 "d8f0c8f57f10b5cc3fc3e8caec88e539bb6b319618fb2903bde6ef8729942c83"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1166.0/aos-linux-arm64"
      sha256 "045546ac53b5a972f491686be1ef52796cb7e6264a6673442e0ea5c05cc08b4a"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1166.0/aoscompose-linux-arm64"
        sha256 "045546ac53b5a972f491686be1ef52796cb7e6264a6673442e0ea5c05cc08b4a"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1166.0/aosguard-linux-arm64"
        sha256 "b61f0b7998c7b3a3e7b88ae83fccd1c092f1824e85c25b625036d77cbac68eb8"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1166.0/treehouse-linux-arm64"
        sha256 "9b18bd247cd8f9aef0b484ca37a79ee2832589f64a52435fedc5ed99d3179f7c"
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
