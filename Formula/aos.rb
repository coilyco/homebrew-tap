class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1005.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1005.0/aos-darwin-arm64"
    sha256 "8d64e9e228f6dda53f8861742ba68a6d721251416d661e630f0a4d95bec3e2a6"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1005.0/aoscompose-darwin-arm64"
      sha256 "8d64e9e228f6dda53f8861742ba68a6d721251416d661e630f0a4d95bec3e2a6"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1005.0/aosguard-darwin-arm64"
      sha256 "0e616a6464f89144e07302fa77e0efeb927efbddc46a1ced14448adbe7e940f2"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1005.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "c23fd888d220c898cb56baa926dba473a85fc8fea081530fd57e9fd957ff9063"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1005.0/aos-linux-amd64"
      sha256 "c916d1de905134bd65ed06e1474bffdc453df8cb93196509965991849672c485"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1005.0/aoscompose-linux-amd64"
        sha256 "c916d1de905134bd65ed06e1474bffdc453df8cb93196509965991849672c485"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1005.0/aosguard-linux-amd64"
        sha256 "5d894a157524b7e69ecb143873c9d8c85ce26897b17fa437f8439c67923b7684"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1005.0/treehouse-linux-amd64"
        sha256 "4f4c2fa94173693f4648958fe336aa5e4c00ca279ae7e880b660eefa439e7707"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1005.0/aos-linux-arm64"
      sha256 "5c4ff2f8873cdf92e1c7f978ed4891386110ae7865a4903e7103601ad63aa37f"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1005.0/aoscompose-linux-arm64"
        sha256 "5c4ff2f8873cdf92e1c7f978ed4891386110ae7865a4903e7103601ad63aa37f"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1005.0/aosguard-linux-arm64"
        sha256 "791a2458e7a4dc2cbf47fa46a360081c9b3e7ebb6082602d6ddba1ed2a61fddc"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1005.0/treehouse-linux-arm64"
        sha256 "be88cc229142c26efc6eedf916014345dfb3d129c7fa9f4f7311f021e91bdd6a"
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
