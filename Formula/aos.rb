class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1020.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1020.0/aos-darwin-arm64"
    sha256 "6a9057d6dd1f98da79e51fb659b27342a7efafce751ec2a8ddb93d29292984cf"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1020.0/aoscompose-darwin-arm64"
      sha256 "6a9057d6dd1f98da79e51fb659b27342a7efafce751ec2a8ddb93d29292984cf"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1020.0/aosguard-darwin-arm64"
      sha256 "64bf79238dcad07c12090648b369a9ffada4dc65fb32a06cda2a1b43ede40ab4"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1020.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "a2858cd40c9163d4526090e8c2da255ce95c2e5146d3898c4f4d3dc19a8af644"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1020.0/aos-linux-amd64"
      sha256 "6f8b5dd8913ea932a9f5de8fb46cd425f523def3bac668b6a26c5a0a21576091"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1020.0/aoscompose-linux-amd64"
        sha256 "6f8b5dd8913ea932a9f5de8fb46cd425f523def3bac668b6a26c5a0a21576091"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1020.0/aosguard-linux-amd64"
        sha256 "19c7b5f2e890a4f8b024b5285ca6eac880e159516a00170c323c41209964f317"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1020.0/treehouse-linux-amd64"
        sha256 "ba7ae01d497c34404e19277c9482c6f08e7b70b586d937952027eaefc5a88b69"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1020.0/aos-linux-arm64"
      sha256 "be2140f4c7906cc303650e14e0c5325a9f56c42810e511b8305aa829c7196df9"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1020.0/aoscompose-linux-arm64"
        sha256 "be2140f4c7906cc303650e14e0c5325a9f56c42810e511b8305aa829c7196df9"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1020.0/aosguard-linux-arm64"
        sha256 "f6c7cb10f650aa9df23f8441be801aef16760d92cf2ad68f24210f7ed90c00c1"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1020.0/treehouse-linux-arm64"
        sha256 "6594a932c0968c0fecdd2b35689ea7f41ef62a9299bd179d94c8e1bdded12a94"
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
