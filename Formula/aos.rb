class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.774.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.774.0/aos-darwin-arm64"
    sha256 "43f83a4ef22c9eb7fbfc074d68b98ffe6c503c08010ed5e8122cc4b7c3513c5f"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.774.0/aoscompose-darwin-arm64"
      sha256 "43f83a4ef22c9eb7fbfc074d68b98ffe6c503c08010ed5e8122cc4b7c3513c5f"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.774.0/aosguard-darwin-arm64"
      sha256 "1009e44cac7ab57d787306da99b46004fe8a3881af5a242dba33f9c00b2c649a"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.774.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "4f0738f55d248553cca891fb7875dc32fb0ed1e2d923fc30d0890421747f8e07"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.774.0/aos-linux-amd64"
      sha256 "6a82e89fe97a0bb33338dd0307ee5a906fdb6182f25af9ab427cce3093a4b534"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.774.0/aoscompose-linux-amd64"
        sha256 "6a82e89fe97a0bb33338dd0307ee5a906fdb6182f25af9ab427cce3093a4b534"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.774.0/aosguard-linux-amd64"
        sha256 "d55e2766b6dbba6c5ac90cbfe101ee57d71d439200b44847b7e0a72f5d6aa785"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.774.0/treehouse-linux-amd64"
        sha256 "93bb1c8950ae0699c1a175131de9f4b056a40d0639c4ccd997c3892cc47b902c"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.774.0/aos-linux-arm64"
      sha256 "6741f62e89798ef4d4362dad7497625ae3b1d9fbda7e060d40b8795d0e4d460e"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.774.0/aoscompose-linux-arm64"
        sha256 "6741f62e89798ef4d4362dad7497625ae3b1d9fbda7e060d40b8795d0e4d460e"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.774.0/aosguard-linux-arm64"
        sha256 "f1e1708c1cf144de992412c978e2ea213255d2f3aa3da77f417940cfed5c0106"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.774.0/treehouse-linux-arm64"
        sha256 "f45fb1350a6bf01461a1e8555e71e96714cba1dda4002ee218ef6bf0cadeb01b"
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
