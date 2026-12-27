class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1071.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1071.0/aos-darwin-arm64"
    sha256 "75450503cbeb0afc1c7c04a111605f2e5b704ba3da1efa46191876671daf8552"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1071.0/aoscompose-darwin-arm64"
      sha256 "75450503cbeb0afc1c7c04a111605f2e5b704ba3da1efa46191876671daf8552"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1071.0/aosguard-darwin-arm64"
      sha256 "84b7a10881515f409315b4bdcf2b8f830a4bb139381480b98f0d0f5d5684fbaf"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1071.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "4ecee7d55e90c232bbc946d7245c5489ca94ebb5502403445da042f8385bc6fd"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1071.0/aos-linux-amd64"
      sha256 "19eb2d791651f6063263f4cc0a4a5bd983ff73858e3efd41ea52301cf78086a2"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1071.0/aoscompose-linux-amd64"
        sha256 "19eb2d791651f6063263f4cc0a4a5bd983ff73858e3efd41ea52301cf78086a2"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1071.0/aosguard-linux-amd64"
        sha256 "5109fd2f3c09d3cdcfa162520456181f3254160e24303faf1bdb7aa3a8db2c10"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1071.0/treehouse-linux-amd64"
        sha256 "2e07c4737ea5f661d7d1de5cba5cfd13eecd4ad77071d1f11fd975470742743c"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1071.0/aos-linux-arm64"
      sha256 "b0e569461409d3e7262e606cd1bb927b87d1b5703f3dab0f695dbd876dba3c76"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1071.0/aoscompose-linux-arm64"
        sha256 "b0e569461409d3e7262e606cd1bb927b87d1b5703f3dab0f695dbd876dba3c76"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1071.0/aosguard-linux-arm64"
        sha256 "54ca45ae19e9890120b0c721307bb37c8cb41e6bcc07a080491c3288bf1481bc"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1071.0/treehouse-linux-arm64"
        sha256 "77bb137fb3d9f9b1dab7dd793ca614ac4d8c3d2b5905cd450e0ee61447c09aca"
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
