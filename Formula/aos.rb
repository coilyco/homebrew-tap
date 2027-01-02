class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1213.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1213.0/aos-darwin-arm64"
    sha256 "5f55f1459652311199b4eb8278d9657827a02eacc1bd88cd5fd904ae80c090fd"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1213.0/aoscompose-darwin-arm64"
      sha256 "5f55f1459652311199b4eb8278d9657827a02eacc1bd88cd5fd904ae80c090fd"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1213.0/aosguard-darwin-arm64"
      sha256 "f0127a9c94735bf584c63f3c398d7333cd07d303789a4e0bf5c58c8ff38bdaef"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1213.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "039bf2052947e6e8116c42a92b772a7dfac83388883be6437f1be2d314595b6c"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1213.0/aos-linux-amd64"
      sha256 "59c748cca888b50fba2860b4773f3c93989f89190b154bcbf9b27e1f90ec1c67"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1213.0/aoscompose-linux-amd64"
        sha256 "59c748cca888b50fba2860b4773f3c93989f89190b154bcbf9b27e1f90ec1c67"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1213.0/aosguard-linux-amd64"
        sha256 "18bb5ced6a7615ecd535d4afcfe3375424866b4fd8cfa81559ca49add92e9689"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1213.0/treehouse-linux-amd64"
        sha256 "f7f9678bb4ad68f1ffb1ca12a9ea97bd80597745240c480c49dd3f95b3fe3041"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1213.0/aos-linux-arm64"
      sha256 "9dea5dd01b4da18cfa4335ebd7f6f65572e3776639082cc15156897f84d5c743"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1213.0/aoscompose-linux-arm64"
        sha256 "9dea5dd01b4da18cfa4335ebd7f6f65572e3776639082cc15156897f84d5c743"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1213.0/aosguard-linux-arm64"
        sha256 "29c13f52c684847c956bc66b32444316e52614233bad1f14f17b5c56d2471c11"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1213.0/treehouse-linux-arm64"
        sha256 "18cfd58110eb3559ee6f0d851e5144453cc8077666d64a713493ee10d81291f8"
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
