class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1033.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1033.0/aos-darwin-arm64"
    sha256 "518eda0b36182425f313b65e7391ddf098acc3ea718e0c6648735ab77ef9c982"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1033.0/aoscompose-darwin-arm64"
      sha256 "518eda0b36182425f313b65e7391ddf098acc3ea718e0c6648735ab77ef9c982"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1033.0/aosguard-darwin-arm64"
      sha256 "5a534ba7457af857929b6312cbd0c3c6da76d9683e16250dfff1724cb0909032"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1033.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "c7740925bd2d5b97ef4c70bc38e1cf1a582293a7780fbdd66d1960180bdf982f"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1033.0/aos-linux-amd64"
      sha256 "6b05cc50f762508255cb8de462dd4aaafa261c656b0392e753116d08404c4962"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1033.0/aoscompose-linux-amd64"
        sha256 "6b05cc50f762508255cb8de462dd4aaafa261c656b0392e753116d08404c4962"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1033.0/aosguard-linux-amd64"
        sha256 "45e13074861ef54403441ea54f7eabde5970699a6020708de8390250f36cb998"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1033.0/treehouse-linux-amd64"
        sha256 "4c1a3aec626d55a28b8e213bc0ae54c2b2764d8aa579455b12a9e351eefa5d02"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1033.0/aos-linux-arm64"
      sha256 "cf3a4d8c5236469da839f2244c62c47fcc726c3c99b279afb8c71e5b7cd0a18c"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1033.0/aoscompose-linux-arm64"
        sha256 "cf3a4d8c5236469da839f2244c62c47fcc726c3c99b279afb8c71e5b7cd0a18c"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1033.0/aosguard-linux-arm64"
        sha256 "f780aac42b5663e5cb3750e7893d73fb45f5785c94be7dc6a20e0ee1bca4cdb6"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1033.0/treehouse-linux-arm64"
        sha256 "bff10a3e6fca252eb7fcaa9fdbdc87d8fbc542f9991b7c5bcb251fae164da2f0"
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
