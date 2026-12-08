class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.771.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.771.0/aos-darwin-arm64"
    sha256 "c0e276c581d9adfa8173b9921bd5d830a87dfb5339e839c1042e6ff51bd6037d"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.771.0/aoscompose-darwin-arm64"
      sha256 "c0e276c581d9adfa8173b9921bd5d830a87dfb5339e839c1042e6ff51bd6037d"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.771.0/aosguard-darwin-arm64"
      sha256 "09bdf9ef00a9f467f0628ee911256c021f4f3c89d0077a49b5f9fe244fba96ea"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.771.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "391515b23f126e45cbd7d60fca450cef9b8df76b9687f7a891e64870535c1711"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.771.0/aos-linux-amd64"
      sha256 "f3a988a8568ec29b19d72460474fa2b6415edaf19baf7e2f048665e85e0aef00"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.771.0/aoscompose-linux-amd64"
        sha256 "f3a988a8568ec29b19d72460474fa2b6415edaf19baf7e2f048665e85e0aef00"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.771.0/aosguard-linux-amd64"
        sha256 "407c1d72ad3199bbfe0be31865fd05793f5c5540f8bcdc026c406897ae72fa5a"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.771.0/treehouse-linux-amd64"
        sha256 "ea312b518af1fc4f36aada8816f5ea5352ac56cee025a844b40cd4239002b329"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.771.0/aos-linux-arm64"
      sha256 "5ed838c37da21cd6edc8c1fb5bd3c54709e7751e8b17f807e700223551f04da7"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.771.0/aoscompose-linux-arm64"
        sha256 "5ed838c37da21cd6edc8c1fb5bd3c54709e7751e8b17f807e700223551f04da7"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.771.0/aosguard-linux-arm64"
        sha256 "841f9e68895d90007a9dd021a973477fd65701eacf7ab9fcf3b3a628fc35f152"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.771.0/treehouse-linux-arm64"
        sha256 "7bf09523b03f179b4b06fc1cd0521af5b46b6c2e7b5c7f7b185173b4a7e29c42"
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
