class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1108.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1108.0/aos-darwin-arm64"
    sha256 "c26e986243c80b1567d55719c50a37d42e026513348d4265013a3f4a4e50029a"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1108.0/aoscompose-darwin-arm64"
      sha256 "c26e986243c80b1567d55719c50a37d42e026513348d4265013a3f4a4e50029a"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1108.0/aosguard-darwin-arm64"
      sha256 "90000830f32663fb631545d3dfb989360a98e51ecb04341c2aae0c2edd40caff"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1108.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "86d5f4796b5491f4d11e48360b0513f39b7ff05b731de6047111716fa6cad239"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1108.0/aos-linux-amd64"
      sha256 "e56a8b1807d40353150061611455ca7dfb4581d266932f99ccd1de0545ab2239"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1108.0/aoscompose-linux-amd64"
        sha256 "e56a8b1807d40353150061611455ca7dfb4581d266932f99ccd1de0545ab2239"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1108.0/aosguard-linux-amd64"
        sha256 "12810d942507def57591bfab09415b75106d7f19c44692ec9a80246763f4ca4d"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1108.0/treehouse-linux-amd64"
        sha256 "adb1e244051e92ca1c973bb840669c31fc9e0b6ec9e5c7243eaa7cfdc4868f4c"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1108.0/aos-linux-arm64"
      sha256 "4f2e31c6dec205e59456703fc3966bdd29fb4a49609b00f176f16dc74c4cd0ad"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1108.0/aoscompose-linux-arm64"
        sha256 "4f2e31c6dec205e59456703fc3966bdd29fb4a49609b00f176f16dc74c4cd0ad"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1108.0/aosguard-linux-arm64"
        sha256 "6b783bbd8c264e5f40d8bfc63eea6b3785dbfa24afe14f1eeb4d85d24aeafa16"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1108.0/treehouse-linux-arm64"
        sha256 "443c9fc98862101605dd0676d62f2f6c75b92dd4ffd6d42f543356fd21e0572b"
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
