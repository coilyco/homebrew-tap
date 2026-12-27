class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1065.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1065.0/aos-darwin-arm64"
    sha256 "ae3ff38feffa07f404e6d31cebc1addb2d8abf6736f918be652bbce01cb5b7a9"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1065.0/aoscompose-darwin-arm64"
      sha256 "ae3ff38feffa07f404e6d31cebc1addb2d8abf6736f918be652bbce01cb5b7a9"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1065.0/aosguard-darwin-arm64"
      sha256 "1c8ea8670352e51e2ab4b660bea91db9bc35e55e507a2cec113023d6603a76ae"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1065.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "0c70c725cf601810faf82f1e256816cfb70d76102498d898c584990ae7cfea91"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1065.0/aos-linux-amd64"
      sha256 "b1adb8c584c2144da05e5f1a115d2fe6c9617795aaf9d521b2087a11e4e0e801"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1065.0/aoscompose-linux-amd64"
        sha256 "b1adb8c584c2144da05e5f1a115d2fe6c9617795aaf9d521b2087a11e4e0e801"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1065.0/aosguard-linux-amd64"
        sha256 "8846744f04c77a85a68d02ca5aa733a7cf3cf764ff200c17a36b802d3494087d"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1065.0/treehouse-linux-amd64"
        sha256 "57945186b46d7803622c7724d2561a3bb145dad68afe30795d86cc3bd83287b6"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1065.0/aos-linux-arm64"
      sha256 "e3a26084a980febf2b10b3a8397780b27a903c618e4d60f95e11af38136e1790"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1065.0/aoscompose-linux-arm64"
        sha256 "e3a26084a980febf2b10b3a8397780b27a903c618e4d60f95e11af38136e1790"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1065.0/aosguard-linux-arm64"
        sha256 "261f89f4d11c5ce93715287c391cc4cd6ba15a6defa245a8a5240f304a2a46a0"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1065.0/treehouse-linux-arm64"
        sha256 "8562eef7fe982695878f00d6157f6e1a16ac5218499d7618fc7a910517fddb4d"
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
