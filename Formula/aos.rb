class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1050.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1050.0/aos-darwin-arm64"
    sha256 "cb7f889de04c301c3babebddd53f90c51e19ac8db61c2da79fa6ad058489ee31"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1050.0/aoscompose-darwin-arm64"
      sha256 "cb7f889de04c301c3babebddd53f90c51e19ac8db61c2da79fa6ad058489ee31"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1050.0/aosguard-darwin-arm64"
      sha256 "b09c091fab93a3f610ddd19e86a07dafd5ef0335caef173d9a77750a68d855ba"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1050.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "839989f3b4fe29f70ba62a5bfd91d412bd77e4bb75b1d051924d5719e51ff835"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1050.0/aos-linux-amd64"
      sha256 "117a99e560b83e27934ec5798c76691e9313f61e8f49ffb41a84912065137692"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1050.0/aoscompose-linux-amd64"
        sha256 "117a99e560b83e27934ec5798c76691e9313f61e8f49ffb41a84912065137692"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1050.0/aosguard-linux-amd64"
        sha256 "ff18bff9d5024d1d602b10d0e2c688de2ce6dfe31522e81a45d7e680dae38156"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1050.0/treehouse-linux-amd64"
        sha256 "7bf4b1ed8891a4d724b1400de4c5e09afdb39515eed4bf4eec68817bb812d708"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1050.0/aos-linux-arm64"
      sha256 "8379dee9cec69f74a87389912adb22afb372e0f92721440f8efcd16321cc2d30"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1050.0/aoscompose-linux-arm64"
        sha256 "8379dee9cec69f74a87389912adb22afb372e0f92721440f8efcd16321cc2d30"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1050.0/aosguard-linux-arm64"
        sha256 "b4b182d914a29ce41d6101d001411feb7163cfc5d720f4a0606533a146be85b3"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1050.0/treehouse-linux-arm64"
        sha256 "5468ee66fc415a54a1296121b5d3827137a1ab95a59c2e4e358b1fd3afc284d7"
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
