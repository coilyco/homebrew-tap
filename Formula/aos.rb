class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1218.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1218.0/aos-darwin-arm64"
    sha256 "dab3628be3a7aeed144d4aa48382d2e10f256aa05732f394908588b22f08490d"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1218.0/aoscompose-darwin-arm64"
      sha256 "dab3628be3a7aeed144d4aa48382d2e10f256aa05732f394908588b22f08490d"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1218.0/aosguard-darwin-arm64"
      sha256 "b87cc0ae4236175e39b109bc589ff950e97a3e6e67a9a6d49b0ab09efcc2f526"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1218.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "7e77c7a9cc03c59b3647bf69d2545f4d1330a455102712f610509c80bfe19ee3"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1218.0/aos-linux-amd64"
      sha256 "453190ff29497220a85b247e57bd356c93491ccb885c3d963b0ee7c8a4138db1"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1218.0/aoscompose-linux-amd64"
        sha256 "453190ff29497220a85b247e57bd356c93491ccb885c3d963b0ee7c8a4138db1"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1218.0/aosguard-linux-amd64"
        sha256 "7c9c6585293f2ed0075447c9826174c22ea434fcb702423dafcbab53f5bde19d"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1218.0/treehouse-linux-amd64"
        sha256 "7dc86dff10d5dccc5566e8a9824879e82e167c4086e43160422317fc68b38225"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1218.0/aos-linux-arm64"
      sha256 "514f042a1d87149d44bb8a12aa4080fcc1d908ac80c8661783ee7b19322972b2"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1218.0/aoscompose-linux-arm64"
        sha256 "514f042a1d87149d44bb8a12aa4080fcc1d908ac80c8661783ee7b19322972b2"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1218.0/aosguard-linux-arm64"
        sha256 "39c5670037a7ff21c9ddbe7398897ca9bc8570fde1ed5fac2dfecc4d43f4f6b0"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1218.0/treehouse-linux-arm64"
        sha256 "c3d77863c3caa861b42236ce37bc95ac00c32388ca016c75480a51de8065e411"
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
    # treectl is the command and treehouse its alias. The aterm link ended with the
    # alias window (COI-4022).
    bin.install_symlink bin/"treehouse" => "treectl"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/aos version")
    assert_match version.to_s, shell_output("#{bin}/aoscompose version")
    assert_match version.to_s, shell_output("#{bin}/aoscomposed version")
    assert_match version.to_s, shell_output("#{bin}/aosguard --version")
    assert_match version.to_s, shell_output("#{bin}/treectl --version")
    assert_match version.to_s, shell_output("#{bin}/treehouse --version")
  end
end
