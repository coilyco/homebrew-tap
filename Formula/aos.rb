class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.865.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.865.0/aos-darwin-arm64"
    sha256 "6ec5afbc47da84da9b7181b378e126f0a18b9cd3ac1935aad57a64a2a3cb7b91"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.865.0/aoscompose-darwin-arm64"
      sha256 "6ec5afbc47da84da9b7181b378e126f0a18b9cd3ac1935aad57a64a2a3cb7b91"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.865.0/aosguard-darwin-arm64"
      sha256 "a6d30db0e8f93dc3549388e3fc9d1ac1eff69810b3d79b15c8d3c26bd9beba5b"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.865.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "40afc7b0bebae7be262e1441f175029af9b1e8d147c7e87b162d43f9a6bba4f0"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.865.0/aos-linux-amd64"
      sha256 "252bf7883d0d85703486bc5c2ffccca8db073bfc0775158958c3247052378995"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.865.0/aoscompose-linux-amd64"
        sha256 "252bf7883d0d85703486bc5c2ffccca8db073bfc0775158958c3247052378995"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.865.0/aosguard-linux-amd64"
        sha256 "1e762d329621e559257020c47f923b31a1fdc49e3cc1f631b63774dfdfb70240"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.865.0/treehouse-linux-amd64"
        sha256 "0dc63e99f6308cb3e194026c155706096a95778b11f4f86c86309d521404826d"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.865.0/aos-linux-arm64"
      sha256 "67247ec20755bed8adcbf42206378aa8c7c53496c8dabb9bb8a7ed9483f8e5c7"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.865.0/aoscompose-linux-arm64"
        sha256 "67247ec20755bed8adcbf42206378aa8c7c53496c8dabb9bb8a7ed9483f8e5c7"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.865.0/aosguard-linux-arm64"
        sha256 "25412a8f65e8dcd1ba037fc2a96552c5e3f3df66e66ee15c80a06a322e049ac4"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.865.0/treehouse-linux-arm64"
        sha256 "b55e2cba29e58436bc9318094c9f7500ab0a2b856eaf3d46db3e1de0e38fbcf6"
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
