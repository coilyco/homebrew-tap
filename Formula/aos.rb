class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.668.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.668.0/aos-darwin-arm64"
    sha256 "4755ef6d832bfe6880a5f682bf5e5355b6d8034ab7205e7b0c5b1b2b0a4d5999"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.668.0/aoscompose-darwin-arm64"
      sha256 "4755ef6d832bfe6880a5f682bf5e5355b6d8034ab7205e7b0c5b1b2b0a4d5999"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.668.0/aosguard-darwin-arm64"
      sha256 "474be4e44e387e2ce6a0ca880751d64570d4fb0b10dbcad96d205611d26ee618"
    end
    resource "aterm" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.668.0/aterm-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "770fadcc4713da82bf5dc48df3afe3a6530f1d1003035b947f210e0fdd65c1ef"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.668.0/aos-linux-amd64"
      sha256 "1140a4296305d691795a8223e1b1618075214f067939b78be87df72305773478"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.668.0/aoscompose-linux-amd64"
        sha256 "1140a4296305d691795a8223e1b1618075214f067939b78be87df72305773478"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.668.0/aosguard-linux-amd64"
        sha256 "ef89fffac0041e8cf4a335d9dee8b9edac4b257e9b5d86dda8977026b03970ab"
      end
      resource "aterm" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.668.0/aterm-linux-amd64"
        sha256 "3bf5c2ce7eafcd8d97673f0b3f051dede04fe9bf08f0725893952879f3cefd83"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.668.0/aos-linux-arm64"
      sha256 "ce99d626cda9dc44b3cf2cf5fa8e0db4c5a59dbe0e53ea438db12531934d5189"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.668.0/aoscompose-linux-arm64"
        sha256 "ce99d626cda9dc44b3cf2cf5fa8e0db4c5a59dbe0e53ea438db12531934d5189"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.668.0/aosguard-linux-arm64"
        sha256 "e63407897b684ff7ea3cbe6a173d15fb8335a9fa19310632f35d78f36963ef51"
      end
      resource "aterm" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.668.0/aterm-linux-arm64"
        sha256 "83b8e0f92f0d5965f723714cdf713bf4679bb51cdaac821d5b3552e9c55a636f"
      end
    end
  end

  def install
    bin.install Dir["aos-*"].first => "aos"
    resource("aoscompose").stage { bin.install Dir["aoscompose-*"].first => "aoscompose" }
    bin.install_symlink bin/"aoscompose" => "aoscomposed"
    resource("aosguard").stage { bin.install Dir["aosguard-*"].first => "aosguard" }
    # macOS installs the signed bundle, whole (:nounzip) because a stage would
    # step into it, and links bin/aterm to its executable. See docs/aos-cli.md.
    if OS.mac?
      resource("aterm").stage do
        system "tar", "-xzf", Dir["*.tar.gz"].first, "-C", prefix
      end
      bin.install_symlink prefix/"Treehouse.app/Contents/MacOS/aterm"
    else
      resource("aterm").stage { bin.install Dir["aterm-*"].first => "aterm" }
    end
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/aos version")
    assert_match version.to_s, shell_output("#{bin}/aoscompose version")
    assert_match version.to_s, shell_output("#{bin}/aoscomposed version")
    assert_match version.to_s, shell_output("#{bin}/aosguard --version")
    assert_match version.to_s, shell_output("#{bin}/aterm --version")
  end
end
