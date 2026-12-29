class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1172.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1172.0/aos-darwin-arm64"
    sha256 "adfa4151a423701bc02a5361512029d0a49e503c539fd4516b1fae40eab63bab"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1172.0/aoscompose-darwin-arm64"
      sha256 "adfa4151a423701bc02a5361512029d0a49e503c539fd4516b1fae40eab63bab"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1172.0/aosguard-darwin-arm64"
      sha256 "3c39c122050567791e2f60058dab11e12704de017c9a68e5688b4b869ad0dbf4"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1172.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "cc4a5ad555974d47b3f162dd75ff1946b7dccd82cfe62db97421304885c1996c"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1172.0/aos-linux-amd64"
      sha256 "840eaeb32489294e65db8e1e16451bab65e253bdc470918a3ba94020e46a7633"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1172.0/aoscompose-linux-amd64"
        sha256 "840eaeb32489294e65db8e1e16451bab65e253bdc470918a3ba94020e46a7633"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1172.0/aosguard-linux-amd64"
        sha256 "a5721b2add402000770a36a01c8d122264a3c94626e83ef4b09255de2984783d"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1172.0/treehouse-linux-amd64"
        sha256 "a7c74d9cf818f22b220e47ad3b670747b21958324299149cc43890cba96d7727"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1172.0/aos-linux-arm64"
      sha256 "fc45c54adf7fec4db052252d9e76abd6cfd50110a5d6ddee4f26542c29a99684"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1172.0/aoscompose-linux-arm64"
        sha256 "fc45c54adf7fec4db052252d9e76abd6cfd50110a5d6ddee4f26542c29a99684"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1172.0/aosguard-linux-arm64"
        sha256 "146743d0797d2081f576ce8ed4edcd971f069e58e6077997c98b2891c76b0d11"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1172.0/treehouse-linux-arm64"
        sha256 "9497e3e35a0bde842ae4fd4635940b02275641b45b0ffda9b72be4baeda89d29"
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
