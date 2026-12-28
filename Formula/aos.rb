class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1124.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1124.0/aos-darwin-arm64"
    sha256 "4814caead7e7252b0ef4ce22ef151dd3ac875dc3f0bc6b096b0ff06c06f67647"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1124.0/aoscompose-darwin-arm64"
      sha256 "4814caead7e7252b0ef4ce22ef151dd3ac875dc3f0bc6b096b0ff06c06f67647"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1124.0/aosguard-darwin-arm64"
      sha256 "1ea3bf816040d6c194a24b2a300ccd686e07a98939dc981dc7607bdc6550a0cb"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1124.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "471b2a5325d2da141b563f6cf8048f1bbd3a0479acb4ab290a3ec056aa144ef3"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1124.0/aos-linux-amd64"
      sha256 "34d93c79e92ae0fe83568c1a8ef44d41ab9899939aeeb78a25e54995102d1001"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1124.0/aoscompose-linux-amd64"
        sha256 "34d93c79e92ae0fe83568c1a8ef44d41ab9899939aeeb78a25e54995102d1001"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1124.0/aosguard-linux-amd64"
        sha256 "2658959ce7943d5aa1964249de10f3cd9799edfa02a95c0cdd13e27d98443066"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1124.0/treehouse-linux-amd64"
        sha256 "b4f7e29e9a1f84f4ce5fd77c85ec8e9f04d55f7613b011061d0eb5026d97ead8"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1124.0/aos-linux-arm64"
      sha256 "4dfd40bdfe783f4b89012d1d5aef7ee876c3f1613acb8d97e27b144c4397389f"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1124.0/aoscompose-linux-arm64"
        sha256 "4dfd40bdfe783f4b89012d1d5aef7ee876c3f1613acb8d97e27b144c4397389f"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1124.0/aosguard-linux-arm64"
        sha256 "823ca7fcd0618dfd7af7237612e414beb3f32bb537c27d858e1a9d1a1a005f6f"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1124.0/treehouse-linux-arm64"
        sha256 "a22f8585357c2b3a56716d39703c33b0fd560dbf83972dbf3b2116ace8407c24"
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
