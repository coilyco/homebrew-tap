class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1122.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1122.0/aos-darwin-arm64"
    sha256 "6ccfd8b438753ecbf6e05be1964f64f5cbd0de909bb4e6db018e4bb6974632d1"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1122.0/aoscompose-darwin-arm64"
      sha256 "6ccfd8b438753ecbf6e05be1964f64f5cbd0de909bb4e6db018e4bb6974632d1"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1122.0/aosguard-darwin-arm64"
      sha256 "e43550391adf0cfe939fd25ae0c64080e136907f35d77cb487cd6553a5dcd6e0"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1122.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "c11f3c42a5e7e25f9be911ebf0b4a06dfecafa305d689e46c3fda695cd201e7a"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1122.0/aos-linux-amd64"
      sha256 "9b2e2bba86519425995f0ca9ab53dac5d4502a8c37db9cac69e351ce01d354d7"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1122.0/aoscompose-linux-amd64"
        sha256 "9b2e2bba86519425995f0ca9ab53dac5d4502a8c37db9cac69e351ce01d354d7"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1122.0/aosguard-linux-amd64"
        sha256 "d6c25671b514d44a8b4e808593d9c3e3bfee000c767e559d40769918a780d6d4"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1122.0/treehouse-linux-amd64"
        sha256 "e0eab4cfb31f403c886a0b403465c19df71c6de324ea0f691f4b2e56d28dcd30"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1122.0/aos-linux-arm64"
      sha256 "01d3d580ae1120c93ceca5f595c56d03ed224efecab9cbb555cf5e80a11dc040"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1122.0/aoscompose-linux-arm64"
        sha256 "01d3d580ae1120c93ceca5f595c56d03ed224efecab9cbb555cf5e80a11dc040"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1122.0/aosguard-linux-arm64"
        sha256 "f982c609401591aad9f0cbd9b7cccf170d1e0b002ed4fa7b611af6cdecb6d0f6"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1122.0/treehouse-linux-arm64"
        sha256 "adc3951667b4ef04a889cbbe4c56cac747f4233e539fcb666dd24ad25ada01dd"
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
