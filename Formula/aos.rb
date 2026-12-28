class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1128.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1128.0/aos-darwin-arm64"
    sha256 "4818fa99e75a53f070cbc5178bb960eee096e1a2953b955636f6ddfaa3402eb2"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1128.0/aoscompose-darwin-arm64"
      sha256 "4818fa99e75a53f070cbc5178bb960eee096e1a2953b955636f6ddfaa3402eb2"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1128.0/aosguard-darwin-arm64"
      sha256 "916eb9cbf6ab48e2f6b3c3c01e8f196ad28dddb8d3794f3bcafe0ac097dcc37d"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1128.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "93817ed74be5ffee2d896b0759c066e00ab5aadd54abaeb0b1cd63d8975ad135"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1128.0/aos-linux-amd64"
      sha256 "3e935b7be1627934acb4cebfd25ef1ce7c4a45ca480c3b22a0f3bac2cc0419e5"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1128.0/aoscompose-linux-amd64"
        sha256 "3e935b7be1627934acb4cebfd25ef1ce7c4a45ca480c3b22a0f3bac2cc0419e5"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1128.0/aosguard-linux-amd64"
        sha256 "a5bce93af520f0e9417c6b2ea8634ad682eb79f71fbaf0cfbb17c7a7d216d560"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1128.0/treehouse-linux-amd64"
        sha256 "399a6b380bc8695857af0d58ac96a24541933a897912c2f0ad0abc94bd745807"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1128.0/aos-linux-arm64"
      sha256 "0ae4059c2192b41fa24a4b6d2ce804d20d2d52b90dc57152c9795be524ec2ecb"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1128.0/aoscompose-linux-arm64"
        sha256 "0ae4059c2192b41fa24a4b6d2ce804d20d2d52b90dc57152c9795be524ec2ecb"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1128.0/aosguard-linux-arm64"
        sha256 "240b9cd6549fe9811b0079caa5b744e2d5e64c5cf558d518877ce9ab06005a4a"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1128.0/treehouse-linux-arm64"
        sha256 "47a43605863161a4fd154aa056f191eb333b4603e293bdd84282950768bbf362"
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
