class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.873.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.873.0/aos-darwin-arm64"
    sha256 "f6106027ae9cc712c1ec286f646c55fc7ed7992c0fba4a8322854bad4666bc68"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.873.0/aoscompose-darwin-arm64"
      sha256 "f6106027ae9cc712c1ec286f646c55fc7ed7992c0fba4a8322854bad4666bc68"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.873.0/aosguard-darwin-arm64"
      sha256 "e00d4f75ad3234bb5d98d6e6f7f36d72f81f8245f6948e24304db0a7dc63a5bb"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.873.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "a184c00929f94b04b033277ab8ec9b7461791da4f19c44896d7587ac9c1add6f"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.873.0/aos-linux-amd64"
      sha256 "0299fece93b06065fa97703420a8ee19c054736584f7c703a7a167f8b8010b51"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.873.0/aoscompose-linux-amd64"
        sha256 "0299fece93b06065fa97703420a8ee19c054736584f7c703a7a167f8b8010b51"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.873.0/aosguard-linux-amd64"
        sha256 "519e911633e90d29839437030fbad9d8e83cc68d95d99125e3e992bb252a2a79"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.873.0/treehouse-linux-amd64"
        sha256 "889bffa6cfd276e2014577ab9afe93df29e9545e0b2cddcdf96f03d7f250df64"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.873.0/aos-linux-arm64"
      sha256 "ee258f31263f019a31e070e2d0be4d21f9be6db069cd89b55828e6bf53f519ec"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.873.0/aoscompose-linux-arm64"
        sha256 "ee258f31263f019a31e070e2d0be4d21f9be6db069cd89b55828e6bf53f519ec"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.873.0/aosguard-linux-arm64"
        sha256 "91e84497cdae856277945133d1e1150f65a7eb0150355e5f5f50fe247a5f3789"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.873.0/treehouse-linux-arm64"
        sha256 "003388c521860e200d2b952579986e934e317271d1f856002730dd13af641f8e"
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
