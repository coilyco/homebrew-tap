class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.770.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.770.0/aos-darwin-arm64"
    sha256 "126347326313fca578aa613d08f0448a1fad9ed4720c75cce1d88de95ab38108"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.770.0/aoscompose-darwin-arm64"
      sha256 "126347326313fca578aa613d08f0448a1fad9ed4720c75cce1d88de95ab38108"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.770.0/aosguard-darwin-arm64"
      sha256 "3626e851e166a392b6745dd03d91a7cd5dc368aaa5b87e0c5bad9626df4fbdbb"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.770.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "fa274a28671ff1ede2713719f432351226fcb986d2b1911ede6419073ff8665c"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.770.0/aos-linux-amd64"
      sha256 "7933cc52593cbacd1d34d88b6c47f2efef7e1614c162b22e7ee93133e55da4af"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.770.0/aoscompose-linux-amd64"
        sha256 "7933cc52593cbacd1d34d88b6c47f2efef7e1614c162b22e7ee93133e55da4af"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.770.0/aosguard-linux-amd64"
        sha256 "7a9657c70144a98e93e06daf413a4813792251f6b97ca8fbe2e3967cd06ff93c"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.770.0/treehouse-linux-amd64"
        sha256 "21ad88fb33a42284479cc4e912eccdd4e7e1daef4250babb2e284ff114c17f0a"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.770.0/aos-linux-arm64"
      sha256 "beb306be4efddfd80cffe41bf659f8abafd52722f201e041353fd22d0c18367a"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.770.0/aoscompose-linux-arm64"
        sha256 "beb306be4efddfd80cffe41bf659f8abafd52722f201e041353fd22d0c18367a"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.770.0/aosguard-linux-arm64"
        sha256 "168b5b099f732cd61820baf5cbe8baa9d4b53c0893261deaf9341f1575e3ddf8"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.770.0/treehouse-linux-arm64"
        sha256 "fb7484079e09d099bfbd58463035206f69e0d0b65e1aabf2b76ee16694491118"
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
