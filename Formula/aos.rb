class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.941.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.941.0/aos-darwin-arm64"
    sha256 "0b4126788c5360561a2b8d306604f5a92341eb0846665bd415feccc503d21bb3"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.941.0/aoscompose-darwin-arm64"
      sha256 "0b4126788c5360561a2b8d306604f5a92341eb0846665bd415feccc503d21bb3"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.941.0/aosguard-darwin-arm64"
      sha256 "8d3c5e904fd2e0e4893d77a4aa10077d4f2198608c97f1a68b354563fdf624a4"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.941.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "9324a2f35588a59ab6aea9dc6c27d934a1876bd70a01250310bd33736a47dfe4"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.941.0/aos-linux-amd64"
      sha256 "e675b53ba870e72acffafcfff606e8b16ae39cab835b483fc6f6245527793fda"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.941.0/aoscompose-linux-amd64"
        sha256 "e675b53ba870e72acffafcfff606e8b16ae39cab835b483fc6f6245527793fda"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.941.0/aosguard-linux-amd64"
        sha256 "988d4262b8e811c3057fe793cc82b16919f912a4d7c5933cca4eb5d43f93e529"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.941.0/treehouse-linux-amd64"
        sha256 "e992ef0afa2bb3e83b43df0ae3411d6fcaf6ae7f177230331ef5d84be86ebbf1"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.941.0/aos-linux-arm64"
      sha256 "9aa85fb7815ccd86d8a2f28ded32dc82400d6eafcb7b6633c87e16f1acd589e1"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.941.0/aoscompose-linux-arm64"
        sha256 "9aa85fb7815ccd86d8a2f28ded32dc82400d6eafcb7b6633c87e16f1acd589e1"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.941.0/aosguard-linux-arm64"
        sha256 "ac80b36df86dbef385bb5cc66aacfcc6e29dabf1c3eb8d1127190c4f03522e37"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.941.0/treehouse-linux-arm64"
        sha256 "0595cb6bfdc0960af14cfeacf12d56ed4660589359ee9a7fb6eb052d68462682"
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
