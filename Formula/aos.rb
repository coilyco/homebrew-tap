class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.835.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.835.0/aos-darwin-arm64"
    sha256 "dfc0af04fcd122e98cf71f8ce57364688763dfec8c9a72f1d8d30ddbe04a00d3"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.835.0/aoscompose-darwin-arm64"
      sha256 "dfc0af04fcd122e98cf71f8ce57364688763dfec8c9a72f1d8d30ddbe04a00d3"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.835.0/aosguard-darwin-arm64"
      sha256 "13ae8337bb4d676ec2cfedd5e8b19a2dfbfe6e7d1e484a1052dafd1e76a57b35"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.835.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "88a4cfe1ca7dc5abd0246d099bcce1bffd85744a63f970b9a1c67de2d1c441ee"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.835.0/aos-linux-amd64"
      sha256 "12128961bd3c959d4f5e89aefbb3e01a3beb23b0954974495f7d28c7ecefa16f"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.835.0/aoscompose-linux-amd64"
        sha256 "12128961bd3c959d4f5e89aefbb3e01a3beb23b0954974495f7d28c7ecefa16f"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.835.0/aosguard-linux-amd64"
        sha256 "fd19907aaa58376b5e1f78f8e9dfe6e0bee4033527206c12f2a39d18d48d87b5"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.835.0/treehouse-linux-amd64"
        sha256 "0e603ee00d4d9a16cce5624cb7c96f0f99a24876f1f4f25f8f0e8445a359b310"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.835.0/aos-linux-arm64"
      sha256 "f9cbeffbcc43efc40142c3e2959a32d050aef34be6ac5f5fc6104ddef395b3e0"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.835.0/aoscompose-linux-arm64"
        sha256 "f9cbeffbcc43efc40142c3e2959a32d050aef34be6ac5f5fc6104ddef395b3e0"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.835.0/aosguard-linux-arm64"
        sha256 "d23ea77cd6d1acd457283e576fd440c62824eac7dc57ea81283e2cc41211861b"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.835.0/treehouse-linux-arm64"
        sha256 "366d9c9849dde9d739f9f0f9421baf1f997739de76adad525dd453f445c1beca"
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
