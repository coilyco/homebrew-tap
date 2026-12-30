class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1180.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1180.0/aos-darwin-arm64"
    sha256 "aebce6fc05ca53ca512d78bf506757d6a9833c79dc4f9879d1a62ad02dddb236"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1180.0/aoscompose-darwin-arm64"
      sha256 "aebce6fc05ca53ca512d78bf506757d6a9833c79dc4f9879d1a62ad02dddb236"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1180.0/aosguard-darwin-arm64"
      sha256 "c10330f65420b32ea187dbb9e494cb73e2a8d34475ed952477f5338144f625cb"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1180.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "ce73f550f77ddda3ebc2caa4a8f3787a307b47bc3eee42eb46dbefde8a8d696c"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1180.0/aos-linux-amd64"
      sha256 "8af23e9a03f10f7ec6d0c6834a8f0f0e8523168e1cea3634f8e77cf2156bb002"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1180.0/aoscompose-linux-amd64"
        sha256 "8af23e9a03f10f7ec6d0c6834a8f0f0e8523168e1cea3634f8e77cf2156bb002"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1180.0/aosguard-linux-amd64"
        sha256 "bb26caf08486d7db002b0d4fc15d6f9c8dc044f425fde0432abed46c7d3ffe8a"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1180.0/treehouse-linux-amd64"
        sha256 "042959f617a021e6fc10baa43fb88d06cb6e7cafd6afc20f0024be48252fa685"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1180.0/aos-linux-arm64"
      sha256 "3d6ce1b38e12734627b7cc3e8d35abbc85a5c34bdeca04869a233515c164cab0"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1180.0/aoscompose-linux-arm64"
        sha256 "3d6ce1b38e12734627b7cc3e8d35abbc85a5c34bdeca04869a233515c164cab0"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1180.0/aosguard-linux-arm64"
        sha256 "be972eda606d9a42e584c0f18d3929a4555e29ef126691bb4238f9afd4fa6c35"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1180.0/treehouse-linux-arm64"
        sha256 "29a29720472c4833e7842c9e05a18ea0fc01d0e7554908dd693c12f1070a9f62"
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
