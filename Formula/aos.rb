class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1154.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1154.0/aos-darwin-arm64"
    sha256 "4130f33956ce1b10210bf90a41410b5f090bf9c5777960cda0a77d6535221794"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1154.0/aoscompose-darwin-arm64"
      sha256 "4130f33956ce1b10210bf90a41410b5f090bf9c5777960cda0a77d6535221794"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1154.0/aosguard-darwin-arm64"
      sha256 "37ac1134e413ef91992df26351e1aac874d60bfafe35391a9d50a4fa5b0624e9"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1154.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "d2c37e2bf68c04650044c73e35830f87826d390906dcd47fe56402a115884fe5"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1154.0/aos-linux-amd64"
      sha256 "7e7bef48a33cf9867d2ad0f7b085a502aa6c88337d98d71c79e62547fb21726a"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1154.0/aoscompose-linux-amd64"
        sha256 "7e7bef48a33cf9867d2ad0f7b085a502aa6c88337d98d71c79e62547fb21726a"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1154.0/aosguard-linux-amd64"
        sha256 "abca5406c87dab911616c4c6cb569a6055f77d48ac0aca99adca2df00b94ebe3"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1154.0/treehouse-linux-amd64"
        sha256 "0a2f4b45b2f9ff2b8bcb031cafa3cbc3ae34971150831fcd414245d58cb29e67"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1154.0/aos-linux-arm64"
      sha256 "a0c1a3354492918b21afddfc09bfcb5b912e020aa9e9f91e5142ec58b46b41e4"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1154.0/aoscompose-linux-arm64"
        sha256 "a0c1a3354492918b21afddfc09bfcb5b912e020aa9e9f91e5142ec58b46b41e4"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1154.0/aosguard-linux-arm64"
        sha256 "e2ad64375c7a63a5556a514295b2d3d22ce4769930bc15d9bb9213c14b375427"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1154.0/treehouse-linux-arm64"
        sha256 "c7e5464905bf506820a581aaf2b40f2eaabd9f97633a6608d5b6165951adea1a"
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
