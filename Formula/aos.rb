class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.875.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.875.0/aos-darwin-arm64"
    sha256 "9431a18e20211181f0ea4301700e5e7ae09d361ab0f4ed8bba92a85636288ca1"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.875.0/aoscompose-darwin-arm64"
      sha256 "9431a18e20211181f0ea4301700e5e7ae09d361ab0f4ed8bba92a85636288ca1"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.875.0/aosguard-darwin-arm64"
      sha256 "138f23160b47e78a868fb730babe38184d6fff65b1a56b8da9dbf5fbbe621d8a"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.875.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "311887ee9c423c4b8e7f6d32f75068a8300279a7636337ddf6b05df2043b5bfa"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.875.0/aos-linux-amd64"
      sha256 "9595afb1359afd4e868a0a36be42fe491befb22c0741f9836008cef098d8c444"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.875.0/aoscompose-linux-amd64"
        sha256 "9595afb1359afd4e868a0a36be42fe491befb22c0741f9836008cef098d8c444"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.875.0/aosguard-linux-amd64"
        sha256 "b1e1b7a09335984c56d07d70b7fb9afbc17dd96724ef6f96bd23c49dc831dd69"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.875.0/treehouse-linux-amd64"
        sha256 "282a853e669b5449c7da26e3028d45e51b9a09db26ca894a3766c06e0c36f1cb"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.875.0/aos-linux-arm64"
      sha256 "a52f2857fd26cc5627730229f70a9f380c8776d83c51351ebb6f93e1cae9346c"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.875.0/aoscompose-linux-arm64"
        sha256 "a52f2857fd26cc5627730229f70a9f380c8776d83c51351ebb6f93e1cae9346c"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.875.0/aosguard-linux-arm64"
        sha256 "96fa4a777e36119c4dd3a76b71ba22816c2793f6fb1c57c3c3b5ae2abc9ac9a6"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.875.0/treehouse-linux-arm64"
        sha256 "9379c43ad156a2b3e89a2b8bbb9703244dbd358d0b5871ff382e92e051fcffe9"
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
