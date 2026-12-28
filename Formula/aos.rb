class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1123.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1123.0/aos-darwin-arm64"
    sha256 "2c809052c452680a43aab4c272f15600493d58500c4b014999a8443effa0562b"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1123.0/aoscompose-darwin-arm64"
      sha256 "2c809052c452680a43aab4c272f15600493d58500c4b014999a8443effa0562b"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1123.0/aosguard-darwin-arm64"
      sha256 "12ad65ff30d6ed3c8e07c901794759379e6ac29b10331a8382aefb9fe89ed59f"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1123.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "b794d741ff571a9bdd7d8cb8d8ac63d12bc32382f320fb438fb79cb7dea372e5"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1123.0/aos-linux-amd64"
      sha256 "25ddc87766779852dd8bf43e6abbd8bc910350bbcf3d1a4014cabcfcd64abf19"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1123.0/aoscompose-linux-amd64"
        sha256 "25ddc87766779852dd8bf43e6abbd8bc910350bbcf3d1a4014cabcfcd64abf19"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1123.0/aosguard-linux-amd64"
        sha256 "6d4f3de1991a44146de07bdbcb10dc9a324de513aeed9da010d68f0be89db4eb"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1123.0/treehouse-linux-amd64"
        sha256 "46125c9a32a9d4c295aaa3f9a90172038f03f46f903dbebd014685b3599d72c8"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1123.0/aos-linux-arm64"
      sha256 "b4c4b6626efb7c53a2f9ba147b7e9527e8b8feade8f2fcbaa34844554bf650f3"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1123.0/aoscompose-linux-arm64"
        sha256 "b4c4b6626efb7c53a2f9ba147b7e9527e8b8feade8f2fcbaa34844554bf650f3"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1123.0/aosguard-linux-arm64"
        sha256 "3726f18fbd94baa3469869d5affcdf993e9d4f55e7bb0d2dc840b85e443b1716"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1123.0/treehouse-linux-arm64"
        sha256 "6b62b6dfc35e8eb86995c424975ff73995fb053514ea7974076b703d1ec24055"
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
