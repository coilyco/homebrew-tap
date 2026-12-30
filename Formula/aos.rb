class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1181.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1181.0/aos-darwin-arm64"
    sha256 "796d447be38a88ab8d8d3a92f158a6c0a070ee98f31e41891c0e812dea03bab3"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1181.0/aoscompose-darwin-arm64"
      sha256 "796d447be38a88ab8d8d3a92f158a6c0a070ee98f31e41891c0e812dea03bab3"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1181.0/aosguard-darwin-arm64"
      sha256 "c16531664582cb5d103b786810b0fa1ff9b0e6a821047d8a3599080071c7af60"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1181.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "94559a0651a136130c5e4d6a3ab742718754b70eed2be388df43f2719d443134"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1181.0/aos-linux-amd64"
      sha256 "1c45d799f94c2f866560cab439e757d6025c7f2ac779e9f1734b3cb9856052a5"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1181.0/aoscompose-linux-amd64"
        sha256 "1c45d799f94c2f866560cab439e757d6025c7f2ac779e9f1734b3cb9856052a5"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1181.0/aosguard-linux-amd64"
        sha256 "b2fb906636faae5e31d4002318e404d0119dc3db89852c0679487e974b30929a"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1181.0/treehouse-linux-amd64"
        sha256 "d79cb7ba98356072a0d8354dfbfdaef7713415edc0f498b561b2a6c67b0cf4cc"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1181.0/aos-linux-arm64"
      sha256 "fc965833964728e65fef05d8e5d0d66d47f983d887ba59f7efb806154895eb6e"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1181.0/aoscompose-linux-arm64"
        sha256 "fc965833964728e65fef05d8e5d0d66d47f983d887ba59f7efb806154895eb6e"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1181.0/aosguard-linux-arm64"
        sha256 "1ef8a707f289203bb2f721200eada212f1144a4023a4ddf03758c033b424831a"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1181.0/treehouse-linux-arm64"
        sha256 "4ee62fdbc5abddd1ccd6dfe590e75b89b1217d97755a0e079225ebadea699721"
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
