class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.732.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.732.0/aos-darwin-arm64"
    sha256 "f6c9c08663fafab3c2e80b178ce95d09e215b92c2cbccb2c38b7cbfcd4fd613c"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.732.0/aoscompose-darwin-arm64"
      sha256 "f6c9c08663fafab3c2e80b178ce95d09e215b92c2cbccb2c38b7cbfcd4fd613c"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.732.0/aosguard-darwin-arm64"
      sha256 "72872d4101fec65a874b7d82a598e90dd45d9673cd5d687688f02452e18f5a0d"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.732.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "4c1c64b95d0c3bfe0023e51a78cf03dde02c493c789a5e27bb1f7a571d0cd2f2"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.732.0/aos-linux-amd64"
      sha256 "f14f1ce46f2a6ee6f10714abfe64571cc0821db869032efb675088a659fe9450"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.732.0/aoscompose-linux-amd64"
        sha256 "f14f1ce46f2a6ee6f10714abfe64571cc0821db869032efb675088a659fe9450"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.732.0/aosguard-linux-amd64"
        sha256 "fd7f61167c4a5a4f110fc54db8c8c4eebcdfe46a07c518e138cf5237410d2087"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.732.0/treehouse-linux-amd64"
        sha256 "3f9018da1c27007ebb0da182673c0cc2be22feb8bf05fd3940d40d39d349bcfb"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.732.0/aos-linux-arm64"
      sha256 "712f54fb9e2f2f2acd4dcd6fd067e068ff97a86f6dfa453be436f016b5911cbc"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.732.0/aoscompose-linux-arm64"
        sha256 "712f54fb9e2f2f2acd4dcd6fd067e068ff97a86f6dfa453be436f016b5911cbc"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.732.0/aosguard-linux-arm64"
        sha256 "29b681f120787af57d9587f910d7b4d65e001a2ea61f1ff8f2b4200c02a59b37"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.732.0/treehouse-linux-arm64"
        sha256 "8d91649e66443f2ff5a54dc40c9bb6c87c9576c8c8b31894fd53d42933fbf787"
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
