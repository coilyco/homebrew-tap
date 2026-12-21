class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1060.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1060.0/aos-darwin-arm64"
    sha256 "dc37a23965d03d7bdcb48c0ce45ecbba7b40d47aa94c7231a21db4e640d13e1f"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1060.0/aoscompose-darwin-arm64"
      sha256 "dc37a23965d03d7bdcb48c0ce45ecbba7b40d47aa94c7231a21db4e640d13e1f"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1060.0/aosguard-darwin-arm64"
      sha256 "2384b9144fa87e0a1e3d7a8e230069fc23eafd37b81da5f4d2667da464eaf4a5"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1060.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "d1e89171aa59186941c5b766eccb88eee485153586a6db5bfe0f88eab958759f"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1060.0/aos-linux-amd64"
      sha256 "8fbb6de496f7731db4fa76b6f64cf7699558208828af9e253da6be16a912bc94"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1060.0/aoscompose-linux-amd64"
        sha256 "8fbb6de496f7731db4fa76b6f64cf7699558208828af9e253da6be16a912bc94"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1060.0/aosguard-linux-amd64"
        sha256 "66db0a2b60212e2b759ae529e85a4599154c877a132f01b6649aa2e71ec2f1ae"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1060.0/treehouse-linux-amd64"
        sha256 "12e62428bb5997159aa2658df79623a38d4dab2fe22d3ec48a60d762d4d05e04"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1060.0/aos-linux-arm64"
      sha256 "f7734b18894a2a6588c5eb009b957a21e40f5a6c11875bd3aae527f693214363"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1060.0/aoscompose-linux-arm64"
        sha256 "f7734b18894a2a6588c5eb009b957a21e40f5a6c11875bd3aae527f693214363"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1060.0/aosguard-linux-arm64"
        sha256 "18aafbf81fcd7bfb96ceea42b50ec8c0fe8d9afc8c9dbdacd23e25b2e6d82f0d"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1060.0/treehouse-linux-arm64"
        sha256 "64a7dcfed798c60a5c4d9662cb7b8e70e60f94954347227a574c0477093262cb"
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
