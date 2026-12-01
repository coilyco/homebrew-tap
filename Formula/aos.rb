class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.746.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.746.0/aos-darwin-arm64"
    sha256 "1186ccef235e58d35bec5a0b1665a43b88049e2e88d8ccd94c418685314eee91"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.746.0/aoscompose-darwin-arm64"
      sha256 "1186ccef235e58d35bec5a0b1665a43b88049e2e88d8ccd94c418685314eee91"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.746.0/aosguard-darwin-arm64"
      sha256 "6f788d939fbedd6da31030a5e8f9d659f462adcd010444ab3b5ccf70be953b8d"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.746.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "c126cd356d77406272b0abfd0cb4e47232beb6018d2233f24440787d79ded011"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.746.0/aos-linux-amd64"
      sha256 "09ec6247f3570988ee7846ab56f43b6133e45609408ecf14c435c173d79f16c3"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.746.0/aoscompose-linux-amd64"
        sha256 "09ec6247f3570988ee7846ab56f43b6133e45609408ecf14c435c173d79f16c3"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.746.0/aosguard-linux-amd64"
        sha256 "e7fa0727181c3e58ba88d3248d9fb3771bc5613f67e320f6369a849726769aa6"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.746.0/treehouse-linux-amd64"
        sha256 "5f1c76a1229018abe8365d360ed732410fcc4be3e236d1d7721197ef993032bf"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.746.0/aos-linux-arm64"
      sha256 "07236cf5523f7f1198dcb7a465bf3339c423a7a6556c9c41ae99b9ae4454765f"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.746.0/aoscompose-linux-arm64"
        sha256 "07236cf5523f7f1198dcb7a465bf3339c423a7a6556c9c41ae99b9ae4454765f"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.746.0/aosguard-linux-arm64"
        sha256 "7bb3de0910413b9c8de2f885232bc8581a74e6b81221b59247b4f9dc9c5e9500"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.746.0/treehouse-linux-arm64"
        sha256 "27dd03c77d4d4346dad1ea5c9b85066ed3e7e64c6dd3d670bc68de8af69ac1cf"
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
