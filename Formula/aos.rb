class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.864.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.864.0/aos-darwin-arm64"
    sha256 "bccf387457774dc8984bbeb18c0da9564ad6b617878bdf7c8ad35ef5516c440d"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.864.0/aoscompose-darwin-arm64"
      sha256 "bccf387457774dc8984bbeb18c0da9564ad6b617878bdf7c8ad35ef5516c440d"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.864.0/aosguard-darwin-arm64"
      sha256 "1d5538798804e137bddde434d6492acd10399f9330b87e15ffa6ae8f46ebdb99"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.864.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "466696d10b1894a297327dc84732c51fc1104682741b183a5b0f5094e63ad1a9"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.864.0/aos-linux-amd64"
      sha256 "580458ceb2499c953f722d3995e2674ffffeea910004b4579de61c51ab842a97"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.864.0/aoscompose-linux-amd64"
        sha256 "580458ceb2499c953f722d3995e2674ffffeea910004b4579de61c51ab842a97"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.864.0/aosguard-linux-amd64"
        sha256 "9ac12fbdce1202b9c699c04c88476a938072d8765dc3e15a8efeb3ae50994325"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.864.0/treehouse-linux-amd64"
        sha256 "1f3da37231fd8579044e9b3aeaaca4e200977bb5e8e5d1230a87241f5f452ac1"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.864.0/aos-linux-arm64"
      sha256 "05504818a66c6d029564d66b7b7de2704f1c1592c84c269627920be9e44d25bc"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.864.0/aoscompose-linux-arm64"
        sha256 "05504818a66c6d029564d66b7b7de2704f1c1592c84c269627920be9e44d25bc"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.864.0/aosguard-linux-arm64"
        sha256 "cfe15a1ba2d24ee40091cf41ea4130e8cba6fb56f57a9e0710f2987a9ccc5c9d"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.864.0/treehouse-linux-arm64"
        sha256 "2202b11b1638061bcb58e4b8fbce4683cfff10caa220928cb906e16e1d395466"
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
