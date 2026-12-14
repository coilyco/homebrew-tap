class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.853.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.853.0/aos-darwin-arm64"
    sha256 "03732f607cf21b6a172d0d04cefb6975d19383d4b46821a1465dc1c5a56298a7"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.853.0/aoscompose-darwin-arm64"
      sha256 "03732f607cf21b6a172d0d04cefb6975d19383d4b46821a1465dc1c5a56298a7"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.853.0/aosguard-darwin-arm64"
      sha256 "7c37bfd13be9b3036ff5fe6dd5a3eaa060dd56ef5cb9a58e95a4d427fc3cd319"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.853.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "091c7a137f22fc1436e88faa377e087e3d913bbeb62abe3e22b95125d700833a"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.853.0/aos-linux-amd64"
      sha256 "4cba614a4bebf2437caffdc79d2072e1987411151f7a00fa92a22d0d9d3091e3"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.853.0/aoscompose-linux-amd64"
        sha256 "4cba614a4bebf2437caffdc79d2072e1987411151f7a00fa92a22d0d9d3091e3"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.853.0/aosguard-linux-amd64"
        sha256 "0692ebb74e6fd5ef4746720f57717ec62e9f1303ebb9ab2ca794e9224f826189"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.853.0/treehouse-linux-amd64"
        sha256 "abc2b3676bca10182aa0c00dcb89bacd3e6f5f297ebe59277c4103af09de24c4"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.853.0/aos-linux-arm64"
      sha256 "b3cd4b884440acd2cbba3130a880d6b6e3f26fc0bfa756740085d94d4bd24162"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.853.0/aoscompose-linux-arm64"
        sha256 "b3cd4b884440acd2cbba3130a880d6b6e3f26fc0bfa756740085d94d4bd24162"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.853.0/aosguard-linux-arm64"
        sha256 "29a841e8db99d71529aac4d6a0ada94d763cdc0d9c41a9c69acc8f63b65755b8"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.853.0/treehouse-linux-arm64"
        sha256 "80e55bd675726effc34fae551cf9a495e9ca4eb9d890357b43984acaa799ad40"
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
