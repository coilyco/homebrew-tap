class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.885.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.885.0/aos-darwin-arm64"
    sha256 "1b107b930ed361bdcd512a8ed66a0502abf9dc531c01eb6f1aa97becffacb438"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.885.0/aoscompose-darwin-arm64"
      sha256 "1b107b930ed361bdcd512a8ed66a0502abf9dc531c01eb6f1aa97becffacb438"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.885.0/aosguard-darwin-arm64"
      sha256 "4a96b161c4d4c5318177502163de6704e890d1d47eb6870d27b80d971e55617e"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.885.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "78a47e7d868b91a67856601f521e07baf7873fdbb78a27ac9ef5d30ab51d5586"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.885.0/aos-linux-amd64"
      sha256 "bebbec1b92251611db69d309d6f3c6f82bb5edc2bb3260becb1915491f54b0d7"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.885.0/aoscompose-linux-amd64"
        sha256 "bebbec1b92251611db69d309d6f3c6f82bb5edc2bb3260becb1915491f54b0d7"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.885.0/aosguard-linux-amd64"
        sha256 "215e9c0c35192426b8ff6c7b8f60d6168c0c72954efc882543d70f483d869e64"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.885.0/treehouse-linux-amd64"
        sha256 "fe47747f6eb885b9cc902fb10d379b752dbc194b9e897c6f5b829c90a34730d3"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.885.0/aos-linux-arm64"
      sha256 "743ec0d89b0bdc5263daff3112224e40b8a4a459cabef6ee7994d42a12000d6e"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.885.0/aoscompose-linux-arm64"
        sha256 "743ec0d89b0bdc5263daff3112224e40b8a4a459cabef6ee7994d42a12000d6e"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.885.0/aosguard-linux-arm64"
        sha256 "6025c187c3d58dc4607d2f51246ff4587866d634df2fc7c2b7a90c9215ff70b5"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.885.0/treehouse-linux-arm64"
        sha256 "4177e70690c27494dc3f8201482ca855ad5d4ddaabaa0cc4f69b046bf7768428"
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
