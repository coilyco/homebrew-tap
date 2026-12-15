class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.926.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.926.0/aos-darwin-arm64"
    sha256 "5e43f021dc87124aecef251b8f01d24aeb15c941fbb4e627e554593f707fb757"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.926.0/aoscompose-darwin-arm64"
      sha256 "5e43f021dc87124aecef251b8f01d24aeb15c941fbb4e627e554593f707fb757"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.926.0/aosguard-darwin-arm64"
      sha256 "f2eb8d84a492acef5819a7f21c5f98a2106f2173b79cfeefd3f16c5def2b2882"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.926.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "c28e5d4eb7a6bb54177b67e4539cc6305a72aed1e7c16d026bcd1e769b659339"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.926.0/aos-linux-amd64"
      sha256 "41bb093c64685785f7f1645dd95927bca7b9085a0d7d0c8809be2fcdad0f0042"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.926.0/aoscompose-linux-amd64"
        sha256 "41bb093c64685785f7f1645dd95927bca7b9085a0d7d0c8809be2fcdad0f0042"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.926.0/aosguard-linux-amd64"
        sha256 "235b8220b04daf243be4617bc2a452cbc8a67f39b0f7f5f37cacb349f0f64188"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.926.0/treehouse-linux-amd64"
        sha256 "01eef70a5cb33e3b736d17e8eed779610b9028a8a12bcde8448a3e66de1ab893"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.926.0/aos-linux-arm64"
      sha256 "119f99f86f204e90b25cfa619235b34cecbf9cea11f051f77977cadf6aa8bc8c"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.926.0/aoscompose-linux-arm64"
        sha256 "119f99f86f204e90b25cfa619235b34cecbf9cea11f051f77977cadf6aa8bc8c"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.926.0/aosguard-linux-arm64"
        sha256 "a2f9c06aa0405a27eb5faed328ebfa0c3c77f51030d55692a9dc7834e1267e74"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.926.0/treehouse-linux-arm64"
        sha256 "4eb7d6c5fbabddf7fbf8fa37dfd39d42f207dbe7e52439a822877f85795db4c9"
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
